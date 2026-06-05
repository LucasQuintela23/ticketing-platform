# High-Concurrency Ticketing Platform (Experiment)

Experimental project to study the Test Pyramid in a high-concurrency ticket sales context.

Main goal:

1. Implement the same functional flow across three test layers.
2. Measure and compare execution time, stability, and operational cost across:
   1. Unit tests
   2. Integration tests
   3. E2E tests

## Project Overview

This repository contains a functional prototype with:

1. Backend in FastAPI (Python)
2. Frontend in React + Vite + Tailwind CSS
3. Backend tests with pytest/pytest-asyncio/respx/freezegun
4. E2E tests with Playwright (JavaScript)

Reference functional flow (used in all layers):

1. Login / purchase start
2. Virtual waiting room
3. Seat selection
4. Checkout / payment
5. Ticket issuance (`TICKET_ISSUED`)
6. Cart expiration (10 minutes)

## Architecture

### Backend

Directory: [backend](backend)

Main structure:

1. [backend/src/ticketing/main.py](backend/src/ticketing/main.py): FastAPI app and endpoints
2. [backend/src/ticketing/services/ticket_service.py](backend/src/ticketing/services/ticket_service.py): reservation, expiration, and batch rules
3. [backend/src/ticketing/services/payment_service.py](backend/src/ticketing/services/payment_service.py): gateway integration and resilience

Key points:

1. Endpoint `POST /webhook/pagamento` updates status to `TICKET_ISSUED` when payment is confirmed
2. Payment endpoint handles upstream failures (503/timeout) with friendly responses

### Frontend

Directory: [frontend](frontend)

Main structure:

1. [frontend/src/App.jsx](frontend/src/App.jsx): screen flow (login, waiting room, seats, checkout, success)
2. [frontend/src/index.css](frontend/src/index.css): Tailwind utilities
3. [frontend/playwright.config.js](frontend/playwright.config.js): E2E test configuration

Key points:

1. Visual states use Tailwind classes for strict E2E validation
2. Checkout expires in 10 minutes and redirects to home

### Test Pyramid

1. Unit: [backend/tests/test_ticket_service.py](backend/tests/test_ticket_service.py)
2. Integration: [backend/tests/test_payment_integration.py](backend/tests/test_payment_integration.py)
3. E2E: [frontend/tests/e2e/ticketing.spec.js](frontend/tests/e2e/ticketing.spec.js)

## Technologies

Backend:

1. Python 3.11+
2. FastAPI
3. pytest
4. pytest-asyncio
5. httpx
6. respx
7. freezegun

Frontend:

1. React
2. Vite
3. Tailwind CSS

E2E:

1. Playwright (JavaScript)

Environment:

1. uv (virtual environment and Python tooling)
2. npm (frontend dependencies)

## How to Run

### 1. Create virtual environment (project root)

```bash
uv venv .venv
source .venv/bin/activate
```

### 2. Install backend dependencies

```bash
uv pip install --python .venv/bin/python -e './backend[test]'
```

### 3. Install frontend dependencies

```bash
cd frontend
npm install
cd ..
```

### 4. Start backend and frontend

Simple option:

```bash
./start-dev.sh
```

Option with separate logs:

```bash
./start-dev-logs.sh
```

URLs:

1. Backend: http://localhost:8000
2. Swagger: http://localhost:8000/docs
3. Frontend: http://127.0.0.1:4173

## Running Tests

Makefile shortcuts:

```bash
make test-unit
make test-integration
make test-e2e
```

Direct commands:

Unit:

```bash
cd backend
../.venv/bin/python -m pytest tests/test_ticket_service.py -q
```

Integration:

```bash
cd backend
../.venv/bin/python -m pytest tests/test_payment_integration.py -q
```

E2E:

```bash
cd frontend
npm run test:e2e
```

## Benchmark and Report

Templates for round-based comparison:

1. [docs/test-pyramid-benchmark-template.md](docs/test-pyramid-benchmark-template.md)
2. [docs/test-pyramid-benchmark-template.csv](docs/test-pyramid-benchmark-template.csv)

Recommended fields:

1. Total time per layer
2. Average time per test
3. Standard deviation
4. Flakiness
5. Setup/maintenance cost

## Branching and Commit Convention

Branch strategy:

1. `development` -> `staging` -> `main`

Commit standard:

1. https://github.com/iuricode/padroes-de-commits

Internal references:

1. [.github/instructions/branching-strategy.instructions.md](.github/instructions/branching-strategy.instructions.md)
2. [.github/instructions/commit-convention.instructions.md](.github/instructions/commit-convention.instructions.md)
