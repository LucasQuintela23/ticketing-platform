import asyncio

import httpx
import pytest
import pytest_asyncio
from fastapi.testclient import TestClient

from ticketing.main import create_app


@pytest.fixture(scope="function")
def event_loop():
    """Function-scoped event loop to avoid state leakage between tests."""
    loop = asyncio.new_event_loop()
    yield loop
    loop.close()


@pytest.fixture(scope="function")
def app():
    return create_app()


@pytest.fixture(scope="function")
def client(app):
    with TestClient(app) as test_client:
        yield test_client


@pytest_asyncio.fixture(scope="function")
async def async_client(app):
    transport = httpx.ASGITransport(app=app)
    async with httpx.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c
