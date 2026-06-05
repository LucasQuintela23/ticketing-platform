from __future__ import annotations

import asyncio
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone


class SeatUnavailableError(Exception):
    """Raised when a seat cannot be reserved because it is currently locked."""


@dataclass(slots=True)
class SeatHold:
    seat_id: str
    user_id: str
    expires_at: datetime


class TicketService:
    def __init__(self, hold_ttl_minutes: int = 10) -> None:
        self.hold_ttl = timedelta(minutes=hold_ttl_minutes)
        self._holds: dict[str, SeatHold] = {}
        self._seat_locks: dict[str, asyncio.Lock] = {}

    def _now(self) -> datetime:
        return datetime.now(timezone.utc)

    async def reserve_seat(self, seat_id: str, user_id: str) -> SeatHold:
        lock = self._seat_locks.setdefault(seat_id, asyncio.Lock())

        async with lock:
            hold = self._holds.get(seat_id)
            if hold and hold.expires_at > self._now():
                raise SeatUnavailableError(f"Seat {seat_id} is unavailable")

            expires_at = self._now() + self.hold_ttl
            new_hold = SeatHold(seat_id=seat_id, user_id=user_id, expires_at=expires_at)
            self._holds[seat_id] = new_hold
            return new_hold

    async def release_expired_holds(self) -> int:
        now = self._now()
        expired = [seat_id for seat_id, hold in self._holds.items() if hold.expires_at <= now]
        for seat_id in expired:
            del self._holds[seat_id]
        return len(expired)

    def is_seat_available(self, seat_id: str) -> bool:
        hold = self._holds.get(seat_id)
        if not hold:
            return True
        return hold.expires_at <= self._now()


def calculate_batch_price(base_price: float, batch_one_limit: int, sold_tickets: int) -> float:
    """Apply a 20% increase when batch one limit is reached."""
    if sold_tickets >= batch_one_limit:
        return round(base_price * 1.2, 2)
    return round(base_price, 2)
