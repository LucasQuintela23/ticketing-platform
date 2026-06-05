import asyncio

import pytest
from freezegun import freeze_time

from ticketing.services.ticket_service import (
    SeatUnavailableError,
    TicketService,
    calculate_batch_price,
)


@pytest.mark.asyncio
async def test_concurrent_reservation_only_first_request_succeeds():
    service = TicketService(hold_ttl_minutes=10)

    async def reserve(user_id: str):
        return await service.reserve_seat("A-01", user_id)

    results = await asyncio.gather(
        reserve("user-1"),
        reserve("user-2"),
        return_exceptions=True,
    )

    successes = [result for result in results if not isinstance(result, Exception)]
    failures = [result for result in results if isinstance(result, Exception)]

    assert len(successes) == 1
    assert len(failures) == 1
    assert isinstance(failures[0], SeatUnavailableError)


@pytest.mark.asyncio
async def test_cart_expiration_releases_seat_after_ten_minutes():
    service = TicketService(hold_ttl_minutes=10)

    with freeze_time("2026-06-04 10:00:00", tz_offset=0):
        await service.reserve_seat("B-02", "user-1")
        assert service.is_seat_available("B-02") is False

    with freeze_time("2026-06-04 10:10:01", tz_offset=0):
        released = await service.release_expired_holds()
        assert released == 1
        assert service.is_seat_available("B-02") is True


@pytest.mark.parametrize(
    ("sold_tickets", "expected"),
    [
        (0, 100.0),
        (99, 100.0),
        (100, 120.0),
        (350, 120.0),
    ],
)
def test_batch_price_adds_twenty_percent_after_batch_one_limit(sold_tickets, expected):
    final_price = calculate_batch_price(base_price=100.0, batch_one_limit=100, sold_tickets=sold_tickets)
    assert final_price == expected
