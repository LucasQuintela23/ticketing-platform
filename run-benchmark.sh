#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_DIR="$ROOT_DIR/docs"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
RAW_OUTPUT_FILE="$OUTPUT_DIR/benchmark-results-$TIMESTAMP.csv"
SUMMARY_OUTPUT_FILE="$OUTPUT_DIR/benchmark-summary-$TIMESTAMP.csv"

# Benchmark controls: change defaults here or override with env vars/CLI args.
DEFAULT_MEASURED_ROUNDS="30"
DEFAULT_WARMUP_ROUNDS="1"

MEASURED_ROUNDS="${BENCHMARK_MEASURED_ROUNDS:-${1:-$DEFAULT_MEASURED_ROUNDS}}"
WARMUP_ROUNDS="${BENCHMARK_WARMUP_ROUNDS:-${2:-$DEFAULT_WARMUP_ROUNDS}}"
TIME_BIN="/usr/bin/time"

if [[ ! "$MEASURED_ROUNDS" =~ ^[0-9]+$ ]] || [[ "$MEASURED_ROUNDS" -lt 1 ]]; then
  echo "Usage: ./run-benchmark.sh [measured_rounds>=1] [warmup_rounds>=0]"
  echo "Or set env vars: BENCHMARK_MEASURED_ROUNDS and BENCHMARK_WARMUP_ROUNDS"
  exit 1
fi

if [[ ! "$WARMUP_ROUNDS" =~ ^[0-9]+$ ]]; then
  echo "Usage: ./run-benchmark.sh [measured_rounds>=1] [warmup_rounds>=0]"
  echo "Or set env vars: BENCHMARK_MEASURED_ROUNDS and BENCHMARK_WARMUP_ROUNDS"
  exit 1
fi

if ! command -v make >/dev/null 2>&1; then
  echo "Error: make is not installed or not available in PATH"
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

cat > "$RAW_OUTPUT_FILE" << 'CSV'
global_round,phase,measured_round,layer,suite,flow,parallelism_policy,workers,tests_total,tests_pass,tests_fail,time_total_s,cpu_total_s,throughput_tps,command_exit_code,notes
CSV

run_layer() {
  local global_round="$1"
  local phase="$2"
  local measured_round="$3"
  local layer="$4"
  local suite="$5"
  local cmd="$6"
  local workers="$7"
  local flow="ticket_purchase_end_to_end_equivalent"
  local parallelism_policy="serial"

  local tmp_out
  tmp_out="$(mktemp)"
  local tmp_time
  tmp_time="$(mktemp)"

  local start_ns end_ns elapsed_ns elapsed_s exit_code
  start_ns="$(date +%s%N)"

  set +e
  if [[ -x "$TIME_BIN" ]]; then
    (cd "$ROOT_DIR" && "$TIME_BIN" -f 'TIME_USER=%U\nTIME_SYS=%S' -o "$tmp_time" bash -lc "$cmd") >"$tmp_out" 2>&1
  else
    (cd "$ROOT_DIR" && bash -lc "$cmd") >"$tmp_out" 2>&1
  fi
  exit_code="$?"
  set -e

  end_ns="$(date +%s%N)"
  elapsed_ns=$((end_ns - start_ns))
  elapsed_s="$(awk -v ns="$elapsed_ns" 'BEGIN { printf "%.3f", ns/1000000000 }')"

  local cpu_total_s
  cpu_total_s="NA"

  if [[ -s "$tmp_time" ]]; then
    local cpu_user_s cpu_system_s
    cpu_user_s="$(grep '^TIME_USER=' "$tmp_time" | tail -1 | cut -d'=' -f2 || true)"
    cpu_system_s="$(grep '^TIME_SYS=' "$tmp_time" | tail -1 | cut -d'=' -f2 || true)"

    cpu_user_s="${cpu_user_s:-NA}"
    cpu_system_s="${cpu_system_s:-NA}"

    if [[ "$cpu_user_s" != "NA" && "$cpu_system_s" != "NA" ]]; then
      cpu_total_s="$(awk -v u="$cpu_user_s" -v s="$cpu_system_s" 'BEGIN { printf "%.3f", u+s }')"
    fi
  fi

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

  local throughput_tps
  throughput_tps="0.000"
  if [[ "$elapsed_s" != "0.000" ]]; then
    throughput_tps="$(awk -v pass="$tests_pass" -v t="$elapsed_s" 'BEGIN { if (t > 0) printf "%.3f", pass/t; else print "0.000" }')"
  fi

  local notes
  if [[ "$exit_code" -eq 0 ]]; then
    notes="ok"
  else
    notes="failed"
  fi

  printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' \
    "$global_round" "$phase" "$measured_round" "$layer" "$suite" "$flow" "$parallelism_policy" "$workers" "$tests_total" "$tests_pass" "$tests_fail" "$elapsed_s" "$cpu_total_s" "$throughput_tps" "$exit_code" "$notes" >> "$RAW_OUTPUT_FILE"

  if [[ "$exit_code" -ne 0 ]]; then
    echo
    echo "Layer '$layer' failed on global round $global_round ($phase). Output:"
    cat "$tmp_out"
  fi

  rm -f "$tmp_out"
  rm -f "$tmp_time"
}

TOTAL_ROUNDS=$((WARMUP_ROUNDS + MEASURED_ROUNDS))

UNIT_CMD='cd backend && ../.venv/bin/python -m pytest tests/test_ticket_service.py -q'
INTEGRATION_CMD='cd backend && ../.venv/bin/python -m pytest tests/test_payment_integration.py -q'
E2E_CMD='cd frontend && npm run test:e2e -- --workers=1'

echo "Running benchmark for $MEASURED_ROUNDS measured round(s) with $WARMUP_ROUNDS warm-up round(s)..."
for global_round in $(seq 1 "$TOTAL_ROUNDS"); do
  phase="measure"
  measured_round="$global_round"
  if [[ "$global_round" -le "$WARMUP_ROUNDS" ]]; then
    phase="warmup"
    measured_round="0"
  else
    measured_round=$((global_round - WARMUP_ROUNDS))
  fi

  echo "Global round $global_round/$TOTAL_ROUNDS [$phase] - unit"
  run_layer "$global_round" "$phase" "$measured_round" "unit" "test_ticket_service" "$UNIT_CMD" "1"

  echo "Global round $global_round/$TOTAL_ROUNDS [$phase] - integration"
  run_layer "$global_round" "$phase" "$measured_round" "integration" "test_payment_integration" "$INTEGRATION_CMD" "1"

  echo "Global round $global_round/$TOTAL_ROUNDS [$phase] - e2e"
  run_layer "$global_round" "$phase" "$measured_round" "e2e" "ticketing.spec" "$E2E_CMD" "1"
done

python3 - "$RAW_OUTPUT_FILE" "$SUMMARY_OUTPUT_FILE" << 'PY'
import csv
import statistics
import sys
from collections import defaultdict

raw_file = sys.argv[1]
summary_file = sys.argv[2]

groups = defaultdict(list)

with open(raw_file, newline="", encoding="utf-8") as f:
    reader = csv.DictReader(f)
    for row in reader:
        if row.get("phase") != "measure":
            continue
        groups[row["layer"]].append(row)

def to_float(v: str, default: float = 0.0) -> float:
    try:
        return float(v)
    except Exception:
        return default

def mean(vs):
    return statistics.fmean(vs) if vs else 0.0

def median(vs):
    return statistics.median(vs) if vs else 0.0

def stddev(vs):
    return statistics.stdev(vs) if len(vs) > 1 else 0.0

with open(summary_file, "w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow([
        "layer",
        "measured_rounds",
        "parallelism_policy",
        "workers",
        "avg_time_total_s",
        "median_time_total_s",
        "stddev_time_total_s",
        "avg_cpu_total_s",
        "median_cpu_total_s",
        "stddev_cpu_total_s",
        "avg_throughput_tps",
        "median_throughput_tps",
        "stddev_throughput_tps",
        "flaky_runs",
        "flakiness_pct",
        "pass_rate_pct",
    ])

    for layer in ["unit", "integration", "e2e"]:
        rows = groups.get(layer, [])
        n = len(rows)

        times = [to_float(r.get("time_total_s", "0")) for r in rows]
        cpu_totals = [to_float(r.get("cpu_total_s", "0")) for r in rows]
        throughputs = [to_float(r.get("throughput_tps", "0")) for r in rows]

        flaky_runs = sum(
            1
            for r in rows
            if to_float(r.get("command_exit_code", "1"), 1.0) != 0
            or to_float(r.get("tests_fail", "0"), 0.0) > 0
        )
        pass_runs = n - flaky_runs

        flakiness_pct = (flaky_runs / n * 100.0) if n else 0.0
        pass_rate_pct = (pass_runs / n * 100.0) if n else 0.0

        parallelism_policy = rows[0].get("parallelism_policy", "serial") if rows else "serial"
        workers = rows[0].get("workers", "1") if rows else "1"

        writer.writerow([
            layer,
            n,
            parallelism_policy,
            workers,
            f"{mean(times):.3f}",
            f"{median(times):.3f}",
            f"{stddev(times):.3f}",
            f"{mean(cpu_totals):.3f}",
            f"{median(cpu_totals):.3f}",
            f"{stddev(cpu_totals):.3f}",
            f"{mean(throughputs):.3f}",
            f"{median(throughputs):.3f}",
            f"{stddev(throughputs):.3f}",
            flaky_runs,
            f"{flakiness_pct:.2f}",
            f"{pass_rate_pct:.2f}",
        ])
PY

echo

echo "Benchmark completed successfully."
echo "Raw CSV report generated at: $RAW_OUTPUT_FILE"
echo "Summary CSV report generated at: $SUMMARY_OUTPUT_FILE"
