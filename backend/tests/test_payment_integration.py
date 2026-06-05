import httpx
import pytest
import respx


def test_payment_webhook_updates_order_to_ticket_issued(client):
    response = client.post(
        "/webhook/pagamento",
        json={"order_id": "order-1", "status": "paid"},
    )

    assert response.status_code == 200
    assert response.json() == {"order_id": "order-1", "status": "TICKET_ISSUED"}
    assert client.app.state.db.orders["order-1"] == "TICKET_ISSUED"


@pytest.mark.asyncio
@respx.mock
async def test_payment_gateway_http_503_returns_friendly_response(async_client):
    route = respx.post("https://gateway.example.com/payments").mock(
        return_value=httpx.Response(503, json={"detail": "service unavailable"})
    )

    response = await async_client.post(
        "/checkout/payment-intent",
        json={"order_id": "order-2", "amount": 350.0},
    )

    assert route.called is True
    assert response.status_code == 503
    assert "temporarily unavailable" in response.json()["message"].lower()


@pytest.mark.asyncio
@respx.mock
async def test_payment_gateway_timeout_returns_friendly_response(async_client):
    route = respx.post("https://gateway.example.com/payments").mock(
        side_effect=httpx.ReadTimeout("gateway timeout")
    )

    response = await async_client.post(
        "/checkout/payment-intent",
        json={"order_id": "order-3", "amount": 420.0},
    )

    assert route.called is True
    assert response.status_code == 504
    assert "timed out" in response.json()["message"].lower()
