from datetime import datetime, timedelta
from io import StringIO
import json
from pathlib import Path
import unittest
from unittest.mock import patch

from importer.__main__ import main, normalize, write_local
from importer.events import geocode_reviewed, local_start
from importer.mariborinfo import parse_listing

FIXTURES = Path(__file__).parent / "fixtures"
LISTING = (FIXTURES / "listing.html").read_text(encoding="utf-8")
DETAILS = {"900001": (FIXTURES / "details/900001.html").read_text(encoding="utf-8")}
NOW = datetime.fromisoformat("2026-12-17T22:00:00+01:00")
POINTS = json.loads((FIXTURES / "reviewed-venues.json").read_text(encoding="utf-8"))


class ImportTests(unittest.TestCase):
    def test_arrival_grace_retains_started_event_until_one_hour(self):
        event = list(parse_listing(LISTING, {}, synthetic=True))[0]
        before, errors, _ = normalize([LISTING], {}, [], event.starts_at + timedelta(minutes=59, seconds=59), True)
        self.assertFalse(errors)
        self.assertIn(event.identity, [row.identity for row in before])
        expired, errors, _ = normalize([LISTING], {}, [], event.starts_at + timedelta(hours=1), True)
        self.assertFalse(errors)
        self.assertNotIn(event.identity, [row.identity for row in expired])

    def test_listing_uses_visible_time_in_winter_and_summer(self):
        events = list(parse_listing(LISTING, {}))
        self.assertEqual([event.starts_at.isoformat() for event in events],
                         ["2027-01-15T19:45:00+01:00", "2027-07-14T10:30:00+02:00"])
        self.assertIsNone(events[1].venue)
        self.assertIsNone(events[1].latitude)

    def test_detail_start_takes_precedence(self):
        detail = DETAILS["900001"].replace("19:45:00", "19:50:00")
        event = next(parse_listing(LISTING, {"900001": detail}))
        self.assertEqual(event.starts_at.minute, 50)
        self.assertEqual(event.city, "Maribor")

    def test_invalid_detail_and_blank_title_are_rejected(self):
        self.assertIsInstance(next(parse_listing(LISTING, {"900001": "<p>Other page</p>"})), str)
        self.assertIsInstance(next(parse_listing(LISTING.replace("Testni koncert ob Dravi", ""), {})), str)
        self.assertEqual(list(parse_listing("<h1>Maintenance</h1>", {})),
                         ["event listing section is missing"])

    def test_dst_gaps_and_folds_need_offset(self):
        for value in ("2027-03-28T02:15:00", "2027-10-31T02:15:00"):
            with self.assertRaises(ValueError):
                local_start(datetime.fromisoformat(value))
        self.assertEqual(local_start(datetime.fromisoformat("2027-10-31T02:15:00+02:00")).fold, 0)
        self.assertEqual(local_start(datetime.fromisoformat("2027-10-31T02:15:00+01:00")).fold, 1)

    def test_deduplicates_and_rejects_conflicting_copies(self):
        rows, errors, count = normalize([LISTING, LISTING], DETAILS, [], NOW, False)
        self.assertEqual((len(rows), len(errors), count), (2, 0, 2))
        conflicted = LISTING.replace("Testni koncert ob Dravi", "Drug naziv")
        rows, errors, _ = normalize([LISTING, conflicted, LISTING], DETAILS, [], NOW, False)
        self.assertEqual([row.external_id for row in rows], ["900002"])
        self.assertEqual(len(errors), 1)

    def test_geocoding_requires_unique_exact_reviewed_address(self):
        event = next(parse_listing(LISTING, DETAILS, synthetic=True))
        self.assertEqual(geocode_reviewed(event, POINTS).latitude, 46.557)
        self.assertIsNone(geocode_reviewed(event, POINTS * 2).latitude)
        self.assertIsNone(geocode_reviewed(event, [{**POINTS[0], "approved": False}]).latitude)
        with self.assertRaises(ValueError):
            geocode_reviewed(event, [{**POINTS[0], "latitude": 999}])

    def test_local_writer_rejects_remote_and_nonsynthetic_payloads(self):
        with patch("importer.__main__.build_opener") as opener:
            with self.assertRaises(ValueError):
                write_local("https://remote.supabase.co", "test", [{"source": "synthetic"}])
            with self.assertRaises(ValueError):
                write_local("http://127.0.0.1:54321", "test", [{"source": "mariborinfo"}])
            opener.assert_not_called()

    def test_cli_dry_run_emits_portable_json_without_network(self):
        argv = ["importer", str(FIXTURES / "listing.html"),
                "--details-dir", str(FIXTURES / "details"),
                "--reviewed-venues", str(FIXTURES / "reviewed-venues.json"),
                "--synthetic", "--as-of", NOW.isoformat(), "--dry-run"]
        with patch("sys.argv", argv), patch("sys.stdout", new_callable=StringIO) as out, \
                patch("sys.stderr", new_callable=StringIO) as diagnostics, \
                patch("importer.__main__.build_opener") as opener:
            self.assertEqual(main(), 0)
            self.assertTrue(out.getvalue().isascii())
            self.assertEqual(json.loads(out.getvalue())[0]["venue"], "Testno prizorišče A")
            self.assertIn("valid=2 duplicates=0 rejected=0", diagnostics.getvalue())
            opener.assert_not_called()
