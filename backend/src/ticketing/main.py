from __future__ import annotations

from fastapi import FastAPI
from fastapi.responses import JSONResponse
from pydantic import BaseModel, Field

from ticketing.services.payment_service import PaymentGatewayClient


class InMemoryStore:
    def __init__(self) -> None:
        self.orders: dict[str, str] = {}


class PaymentIntentRequest(BaseModel):
    order_id: str
    amount: float = Field(gt=0)


class PaymentWebhookRequest(BaseModel):
    order_id: str
    status: str


def create_app() -> FastAPI:
    app = FastAPI(title="Ticketing Platform API")
    app.state.db = InMemoryStore()
    app.state.gateway = PaymentGatewayClient("https://gateway.example.com")

    @app.post("/checkout/payment-intent")
    async def create_payment_intent(payload: PaymentIntentRequest):
        result = await app.state.gateway.create_payment(payload.order_id, payload.amount)

        if result.ok:
            return {"order_id": payload.order_id, "status": "PAYMENT_PENDING"}

        if result.code == "UPSTREAM_TIMEOUT":
            return JSONResponse(status_code=504, content={"message": result.message})

        return JSONResponse(status_code=503, content={"message": result.message})

    @app.post("/webhook/pagamento")
    async def payment_webhook(payload: PaymentWebhookRequest):
        normalized = payload.status.strip().upper()
        mapped_status = "TICKET_ISSUED" if normalized == "PAID" else normalized
        app.state.db.orders[payload.order_id] = mapped_status
        return {"order_id": payload.order_id, "status": mapped_status}

    return app


app = create_app()
