#!/bin/bash
# Observe NotchFlow CPU, memory and idle wakeups without recording desktop content.
set -euo pipefail
if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "This profiler requires macOS." >&2
  exit 1
fi
DURATION="${1:-1800}"
INTERVAL="${2:-10}"
[[ "$DURATION" =~ ^[0-9]+$ && "$INTERVAL" =~ ^[0-9]+$ ]] || {
  echo "Usage: bash Scripts/profile.sh [duration_seconds] [interval_seconds]" >&2; exit 2;
}
DURATION=$((10#$DURATION))
INTERVAL=$((10#$INTERVAL))
(( DURATION > 0 && INTERVAL > 0 )) || { echo "Both arguments must be positive." >&2; exit 2; }
PID="$(pgrep -x NotchFlow | head -n 1 || true)"
[[ -n "$PID" ]] || { echo "Start NotchFlow before profiling." >&2; exit 1; }
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
COUNTER_DIR="$(mktemp -d "${TMPDIR:-/tmp}/notchflow-profile.XXXXXX")"
COUNTER_BIN="$COUNTER_DIR/counters"
cleanup_counters() {
  rm -f "$COUNTER_BIN"
  rmdir "$COUNTER_DIR"
}
trap cleanup_counters EXIT
if ! /usr/bin/clang -O2 -Wall -Wextra "$SCRIPT_DIR/profile-counters.c" -o "$COUNTER_BIN"; then
  echo "The profiler requires the macOS command line tools to build its counter helper." >&2
  exit 1
fi
OUT="${NOTCHFLOW_PROFILE_OUTPUT:-notchflow-profile-$(date +%Y%m%d-%H%M%S).csv}"
printf 'timestamp,pid,cpu_percent,rss_kb,physical_footprint_kb,idle_wakeups\n' > "$OUT"
echo "Sampling PID $PID for $DURATION seconds, every $INTERVAL seconds -> $OUT"
SECONDS=0
next=0
while :; do
  sample="$(LC_ALL=C ps -p "$PID" -o %cpu=,rss= | awk 'NF==2 {print $1 "," $2}')" || sample=""
  if [[ -z "$sample" ]]; then echo "NotchFlow exited; stopping." >&2; break; fi
  counters="$("$COUNTER_BIN" "$PID" 2>/dev/null)" || counters=,
  printf '%s,%s,%s,%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$PID" "$sample" "$counters" >> "$OUT"
  (( SECONDS >= DURATION )) && break
  # Account for the time spent collecting counters, skipping missed intervals.
  next=$((next + INTERVAL))
  while (( next <= SECONDS && next < DURATION )); do next=$((next + INTERVAL)); done
  (( next > DURATION )) && next="$DURATION"
  delay=$((next - SECONDS))
  (( delay > 0 )) && sleep "$delay"
done
echo "Saved $OUT. RSS is resident memory, not proof of a leak. Compare repeated idle/interactive runs."
