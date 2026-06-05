#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$ROOT_DIR/docs"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
OUTPUT_FILE="$OUTPUT_DIR/benchmark-results-$TIMESTAMP.csv"
ROUNDS="${1:-3}"

if [[ ! "$ROUNDS" =~ ^[0-9]+$ ]] || [[ "$ROUNDS" -lt 1 ]]; then
  echo "Usage: ./run-benchmark.sh [rounds>=1]"
  exit 1
fi

if ! command -v make >/dev/null 2>&1; then
  echo "Error: make is not installed or not available in PATH"
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

cat > "$OUTPUT_FILE" << 'CSV'
round,layer,suite,flow,tests_total,tests_pass,tests_fail,time_total_s,command_exit_code,notes
CSV

run_layer() {
  local round="$1"
  local layer="$2"
  local suite="$3"
  local target="$4"
  local flow="ticket_purchase_end_to_end_equivalent"

  local tmp_out
  tmp_out="$(mktemp)"

  local start_ns end_ns elapsed_ns elapsed_s exit_code
  start_ns="$(date +%s%N)"

  set +e
  (cd "$ROOT_DIR" && make "$target") >"$tmp_out" 2>&1
  exit_code="$?"
  set -e

  end_ns="$(date +%s%N)"
  elapsed_ns=$((end_ns - start_ns))
  elapsed_s="$(awk -v ns="$elapsed_ns" 'BEGIN { printf "%.3f", ns/1000000000 }')"

  local tests_pass tests_fail tests_total
  tests_pass="$(grep -Eo '[0-9]+ passed' "$tmp_out" | tail -1 | awk '{print $1}' || true)"

  local failed_count error_count
  failed_count="$(grep -Eo '[0-9]+ failed' "$tmp_out" | tail -1 | awk '{print $1}' || true)"
  error_count="$(grep -Eo '[0-9]+ errors?' "$tmp_out" | tail -1 | awk '{print $1}' || true)"

  tests_pass="${tests_pass:-0}"
  failed_count="${failed_count:-0}"
  error_count="${error_count:-0}"
  tests_fail=$((failed_count + error_count))
  tests_total=$((tests_pass + tests_fail))

  local notes
  if [[ "$exit_code" -eq 0 ]]; then
    notes="ok"
  else
    notes="failed"
  fi

  printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' \
    "$round" "$layer" "$suite" "$flow" "$tests_total" "$tests_pass" "$tests_fail" "$elapsed_s" "$exit_code" "$notes" >> "$OUTPUT_FILE"

  if [[ "$exit_code" -ne 0 ]]; then
    echo
    echo "Layer '$layer' failed on round $round. Output:"
    cat "$tmp_out"
    rm -f "$tmp_out"
    exit "$exit_code"
  fi

  rm -f "$tmp_out"
}

echo "Running benchmark for $ROUNDS round(s)..."
for round in $(seq 1 "$ROUNDS"); do
  echo "Round $round/$ROUNDS - unit"
  run_layer "$round" "unit" "test_ticket_service" "test-unit"

  echo "Round $round/$ROUNDS - integration"
  run_layer "$round" "integration" "test_payment_integration" "test-integration"

  echo "Round $round/$ROUNDS - e2e"
  run_layer "$round" "e2e" "ticketing.spec" "test-e2e"
done

echo

echo "Benchmark completed successfully."
echo "CSV report generated at: $OUTPUT_FILE"
