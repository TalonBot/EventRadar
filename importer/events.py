"""Normalization and validation shared by event sources."""

from dataclasses import dataclass, replace
from datetime import datetime, timedelta, timezone
from math import isfinite
from urllib.parse import urlsplit
from zoneinfo import ZoneInfo

LOCAL = ZoneInfo("Europe/Ljubljana")
EVENT_GRACE_PERIOD = timedelta(hours=1)


def clean(value: str | None) -> str | None:
    return " ".join(value.split()) or None if value else None


def local_start(value: datetime) -> datetime:
    if value.tzinfo is not None:
        return value.astimezone(LOCAL)
    candidates = {}
    for fold in (0, 1):
        instant = value.replace(tzinfo=LOCAL, fold=fold).astimezone(timezone.utc)
        if instant.astimezone(LOCAL).replace(tzinfo=None) == value:
            candidates[instant] = instant.astimezone(LOCAL)
    if len(candidates) != 1:
        raise ValueError("ambiguous or nonexistent local time")
    return next(iter(candidates.values()))


def https_url(value: str) -> bool:
    url = urlsplit(value)
    return url.scheme == "https" and bool(url.hostname) and not url.username and not url.password


@dataclass(frozen=True)
class Event:
    source: str
    external_id: str
    title: str
    starts_at: datetime
    source_url: str
    venue: str | None = None
    address: str | None = None
    city: str | None = None
    country: str | None = None
    category: str | None = None
    latitude: float | None = None
    longitude: float | None = None
    coordinate_source: str | None = None

    @property
    def identity(self) -> tuple[str, str]:
        return self.source, self.external_id

    def validate(self) -> None:
        if not all(clean(value) for value in (self.source, self.external_id, self.title)):
            raise ValueError("missing source, external ID or title")
        if self.starts_at.utcoffset() is None or not https_url(self.source_url):
            raise ValueError("expected an aware start and an HTTPS source URL")
        coordinates = (self.latitude, self.longitude, self.coordinate_source)
        if any(value is not None for value in coordinates):
            if None in coordinates or not self.venue or not clean(self.coordinate_source):
                raise ValueError("coordinates require a venue, both axes and provenance")
            if not (isfinite(self.latitude) and -90 <= self.latitude <= 90 and
                    isfinite(self.longitude) and -180 <= self.longitude <= 180):
                raise ValueError("invalid coordinates")

    def as_record(self) -> dict:
        return {**vars(self), "starts_at": self.starts_at.isoformat()}


def geocode_reviewed(event: Event, matches: list[dict]) -> Event:
    """Apply one reviewed exact venue/address match. Never use a city centroid."""
    if not all(event_value for event_value in (event.venue, event.address, event.city, event.country)):
        return event
    keys = ("venue", "address", "city", "country")
    expected = tuple(clean(getattr(event, key)).casefold() for key in keys)
    candidates = [
        match for match in matches
        if match.get("approved") is True
        and tuple((clean(match.get(key)) or "").casefold() for key in keys) == expected
    ]
    if len(candidates) != 1:
        return event
    result = candidates[0]
    provenance = clean(result.get("coordinate_source"))
    if not provenance:
        raise ValueError("reviewed coordinate match has no provenance")
    located = replace(event, latitude=float(result["latitude"]),
                      longitude=float(result["longitude"]), coordinate_source=provenance)
    located.validate()
    return located
