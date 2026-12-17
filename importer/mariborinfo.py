"""Parse saved Mariborinfo-shaped HTML. This adapter does not fetch the portal."""

from dataclasses import replace
from datetime import datetime
import re
from urllib.parse import urljoin, urlsplit

from bs4 import BeautifulSoup

from .events import Event, clean, local_start

ORIGIN = "https://mariborinfo.com"
EVENT_PATH = re.compile(r"/dogodek/[^/]+/(\d+)/?")
VISIBLE_TIME = re.compile(r"(\d{1,2})\.\s*(\d{1,2})\.\s*(\d{4})\s+ob\s+(\d{1,2}):(\d{2})")


def identity(value: str) -> tuple[str, str]:
    url = urlsplit(urljoin(ORIGIN, value))
    match = EVENT_PATH.fullmatch(url.path)
    if url.scheme != "https" or url.netloc != "mariborinfo.com" or not match:
        raise ValueError("expected a same-origin event URL")
    return match[1], url._replace(query="", fragment="").geturl()


def text(node) -> str | None:
    return clean(node.get_text(" ", strip=True)) if node else None


def detail_event(html: str, expected_id: str) -> dict:
    soup = BeautifulSoup(html, "html.parser")
    canonical = soup.select_one('link[rel="canonical"][href]')
    event = soup.select_one('[itemtype="https://schema.org/Event"]')
    if not canonical or not event or identity(canonical["href"])[0] != expected_id:
        raise ValueError("detail does not describe this event")
    time = event.select_one('time[itemprop="startDate"][datetime]')
    starts_at = datetime.fromisoformat(time["datetime"]) if time else None
    if starts_at is not None and starts_at.utcoffset() is None:
        raise ValueError("detail startDate has no offset")
    country = text(event.select_one('[itemprop="addressCountry"]'))
    return {
        "starts_at": local_start(starts_at) if starts_at else None,
        "venue": text(event.select_one('[itemprop="location"] a')),
        "address": text(event.select_one('[itemprop="streetAddress"]')),
        "city": text(event.select_one('[itemprop="addressLocality"]')),
        "country": country.upper() if country and len(country) == 2 else None,
    }


def parse_listing(html: str, details: dict[str, str], *, synthetic: bool = False):
    """Yield candidate events or per-card validation errors."""
    soup = BeautifulSoup(html, "html.parser")
    if not soup.select_one(".view-display-id-events"):
        yield "event listing section is missing"
        return
    for article in soup.select(".view-display-id-events article"):
        anchor = article.select_one("section h2 a[href]")
        if not anchor:
            continue
        try:
            external_id, source_url = identity(anchor["href"])
            if synthetic:
                source_url = f"https://example.invalid/dogodek/{external_id}"
            time = article.select_one("section time")
            detail = detail_event(details[external_id], external_id) if external_id in details else {}
            starts_at = detail.get("starts_at")
            if starts_at is None:
                # The listing datetime attribute can contain the month as minutes.
                visible = VISIBLE_TIME.fullmatch(text(time) or "")
                if not visible:
                    raise ValueError("missing or unrecognized visible start time")
                day, month, year, hour, minute = map(int, visible.groups())
                starts_at = local_start(datetime(year, month, day, hour, minute))
            location = clean(" ".join(time.parent.find_all(string=True, recursive=False))) if time else None
            event = Event("synthetic" if synthetic else "mariborinfo", external_id,
                          text(anchor) or "", starts_at, source_url,
                          venue=location, category=clean(article.get("data-category")))
            event = replace(event, **{key: value for key, value in detail.items() if value is not None})
            event.validate()
            yield event
        except ValueError as error:
            yield f"{anchor['href']}: {error}"
