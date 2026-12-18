"""Run a deterministic offline import, optionally writing synthetic data to local Supabase."""

import argparse
from datetime import datetime, timezone
import json
from pathlib import Path
import sys
from urllib.error import URLError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, Request, build_opener
import os

from .events import EVENT_GRACE_PERIOD, Event, geocode_reviewed
from .mariborinfo import parse_listing


def normalize(listings, details, matches, now, synthetic):
    rows = {}
    conflicts = set()
    errors = []
    duplicates = 0
    for listing in listings:
        for item in parse_listing(listing, details, synthetic=synthetic):
            if not isinstance(item, Event):
                errors.append(item)
                continue
            if item.starts_at.astimezone(timezone.utc) + EVENT_GRACE_PERIOD <= now.astimezone(timezone.utc):
                continue
            try:
                item = geocode_reviewed(item, matches)
            except (ValueError, KeyError, TypeError) as error:
                errors.append(f"{item.external_id}: {error}")
                continue
            if item.identity in conflicts:
                continue
            existing = rows.get(item.identity)
            if existing is None:
                rows[item.identity] = item
            elif existing == item:
                duplicates += 1
            else:
                errors.append(f"{item.external_id}: conflicting duplicate")
                del rows[item.identity]
                conflicts.add(item.identity)
    return sorted(rows.values(), key=lambda event: (event.starts_at, event.identity)), errors, duplicates


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def write_local(url: str, key: str, rows: list[dict]) -> None:
    uri = urlsplit(url)
    if (uri.scheme not in {"http", "https"} or uri.hostname not in {"127.0.0.1", "::1", "localhost"}
            or uri.username or uri.password or uri.path not in {"", "/"} or uri.query or uri.fragment):
        raise ValueError("local writing requires a loopback Supabase base URL")
    if not key or any(row["source"] != "synthetic" for row in rows):
        raise ValueError("local writing requires a server key and synthetic records")
    request = Request(url.rstrip("/") + "/rest/v1/rpc/import_local_events",
                      data=json.dumps({"records": rows}).encode(),
                      headers={"apikey": key, "Authorization": f"Bearer {key}",
                               "Content-Type": "application/json"}, method="POST")
    with build_opener(NoRedirect()).open(request, timeout=15):
        pass


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("listing", nargs="+", type=Path)
    parser.add_argument("--details-dir", type=Path)
    parser.add_argument("--reviewed-venues", type=Path)
    parser.add_argument("--as-of", help="ISO timestamp with offset for reproducible runs")
    parser.add_argument("--synthetic", action="store_true")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--dry-run", action="store_true", help="print JSON only (default)")
    mode.add_argument("--write-local", action="store_true")
    args = parser.parse_args()
    try:
        now = datetime.fromisoformat(args.as_of) if args.as_of else datetime.now().astimezone()
        if now.utcoffset() is None:
            raise ValueError("--as-of requires a time-zone offset")
        details = {path.stem: path.read_text(encoding="utf-8")
                   for path in args.details_dir.glob("*.html")} if args.details_dir else {}
        matches = json.loads(args.reviewed_venues.read_text(encoding="utf-8")) if args.reviewed_venues else []
        if not isinstance(matches, list) or not all(isinstance(item, dict) for item in matches):
            raise ValueError("reviewed venues must be an array of objects")
        rows, errors, duplicates = normalize(
            (path.read_text(encoding="utf-8") for path in args.listing), details, matches, now, args.synthetic)
        records = [row.as_record() for row in rows]
        print(f"valid={len(rows)} duplicates={duplicates} rejected={len(errors)}", file=sys.stderr)
        for error in errors:
            print(error, file=sys.stderr)
        if args.write_local:
            if errors or not args.synthetic:
                raise ValueError("local write requires --synthetic and no rejected records")
            if records:
                write_local(os.environ["EVENTRADAR_LOCAL_SUPABASE_URL"],
                            os.environ["EVENTRADAR_LOCAL_SUPABASE_KEY"], records)
        print(json.dumps(records, indent=2))
    except (OSError, KeyError, ValueError, URLError) as error:
        print(f"import failed: {error}", file=sys.stderr)
        return 2
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
