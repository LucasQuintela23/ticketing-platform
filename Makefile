.PHONY: test-unit test-integration test-e2e

PYTHON_BIN := .venv/bin/python
BACKEND_DIR := backend
FRONTEND_DIR := frontend

test-unit:
	cd $(BACKEND_DIR) && ../$(PYTHON_BIN) -m pytest tests/test_ticket_service.py -q

test-integration:
	cd $(BACKEND_DIR) && ../$(PYTHON_BIN) -m pytest tests/test_payment_integration.py -q

test-e2e:
	cd $(FRONTEND_DIR) && npm run test:e2e
