from __future__ import annotations

from dataclasses import dataclass

import httpx


@dataclass(slots=True)
class PaymentResult:
    ok: bool
    code: str
    message: str


class PaymentGatewayClient:
    def __init__(self, base_url: str) -> None:
        self.base_url = base_url.rstrip("/")

    async def create_payment(self, order_id: str, amount: float) -> PaymentResult:
        async with httpx.AsyncClient(timeout=5.0) as client:
            try:
                response = await client.post(
                    f"{self.base_url}/payments",
                    json={"order_id": order_id, "amount": amount},
                )
                response.raise_for_status()
                return PaymentResult(ok=True, code="OK", message="Payment intent created")
            except httpx.HTTPStatusError as exc:
                if exc.response.status_code == 503:
                    return PaymentResult(
                        ok=False,
                        code="UPSTREAM_UNAVAILABLE",
                        message="Payment provider is temporarily unavailable. Please retry.",
                    )
                return PaymentResult(
                    ok=False,
                    code="UPSTREAM_ERROR",
                    message="Payment provider returned an unexpected error.",
                )
            except httpx.TimeoutException:
                return PaymentResult(
                    ok=False,
                    code="UPSTREAM_TIMEOUT",
                    message="Payment provider timed out. Please retry.",
                )
            except httpx.RequestError:
                return PaymentResult(
                    ok=False,
                    code="UPSTREAM_UNAVAILABLE",
                    message="Payment provider is temporarily unavailable. Please retry.",
                )
