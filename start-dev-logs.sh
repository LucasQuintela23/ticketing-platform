#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend"
PYTHON_BIN="$ROOT_DIR/.venv/bin/python"
LOG_DIR="$ROOT_DIR/logs"
BACKEND_LOG="$LOG_DIR/backend.log"
FRONTEND_LOG="$LOG_DIR/frontend.log"

if [[ ! -d "$BACKEND_DIR" ]]; then
  echo "Error: backend directory not found at $BACKEND_DIR"
  exit 1
fi

if [[ ! -d "$FRONTEND_DIR" ]]; then
  echo "Error: frontend directory not found at $FRONTEND_DIR"
  exit 1
fi

if [[ ! -x "$PYTHON_BIN" ]]; then
  echo "Error: Python executable not found at $PYTHON_BIN"
  echo "Create the virtual environment first: uv venv .venv"
  exit 1
fi

if ! command -v npm >/dev/null 2>&1; then
  echo "Error: npm is not installed or not available in PATH"
  exit 1
fi

mkdir -p "$LOG_DIR"
: > "$BACKEND_LOG"
: > "$FRONTEND_LOG"

cleanup() {
  echo
  echo "Stopping services..."
  if [[ -n "${BACKEND_PID:-}" ]] && kill -0 "$BACKEND_PID" 2>/dev/null; then
    kill "$BACKEND_PID" 2>/dev/null || true
  fi
  if [[ -n "${FRONTEND_PID:-}" ]] && kill -0 "$FRONTEND_PID" 2>/dev/null; then
    kill "$FRONTEND_PID" 2>/dev/null || true
  fi
}

trap cleanup INT TERM EXIT

echo "Starting backend on http://localhost:8000"
echo "Backend log: $BACKEND_LOG"
(
  cd "$BACKEND_DIR"
  exec "$PYTHON_BIN" -m uvicorn ticketing.main:app --reload --host 0.0.0.0 --port 8000 >> "$BACKEND_LOG" 2>&1
) &
BACKEND_PID=$!

echo "Starting frontend on http://127.0.0.1:4173"
echo "Frontend log: $FRONTEND_LOG"
(
  cd "$FRONTEND_DIR"
  exec npm run dev -- --host 127.0.0.1 --port 4173 >> "$FRONTEND_LOG" 2>&1
) &
FRONTEND_PID=$!

echo "Both services are running. Press Ctrl+C to stop."
echo "Use these commands to inspect logs:"
echo "  tail -f $BACKEND_LOG"
echo "  tail -f $FRONTEND_LOG"

wait -n "$BACKEND_PID" "$FRONTEND_PID"
EXIT_CODE=$?

echo "One of the services exited unexpectedly. Check logs for details."
exit "$EXIT_CODE"
