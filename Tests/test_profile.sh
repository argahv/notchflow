#!/bin/bash
# Verify CSV formatting with a live process and an unavailable PID.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
cat > "$tmp/bin/uname" <<'EOF'
#!/bin/bash
echo "${TEST_OS:-Darwin}"
EOF
cat > "$tmp/bin/pgrep" <<'EOF'
#!/bin/bash
echo "$TEST_PROFILE_PID"
EOF
cat > "$tmp/bin/ps" <<'EOF'
#!/bin/bash
echo '1.5 2048'
EOF
chmod +x "$tmp/bin/"*
export PATH="$tmp/bin:$PATH" NOTCHFLOW_PROFILE_OUTPUT="$tmp/output.csv" TEST_PROFILE_PID=$$
TEST_OS=Linux bash "$root/Scripts/profile.sh" 1 1 >/dev/null 2>&1 && exit 1
bash "$root/Scripts/profile.sh" 0 1 >/dev/null 2>&1 && exit 1
bash "$root/Scripts/profile.sh" 01 01 >/dev/null
grep -qx 'timestamp,pid,cpu_percent,rss_kb,physical_footprint_kb,idle_wakeups' "$tmp/output.csv"
grep -Eq ",$TEST_PROFILE_PID,1.5,2048,[0-9]+,[0-9]+$" "$tmp/output.csv"
TEST_PROFILE_PID=2147483647 bash "$root/Scripts/profile.sh" 1 1 >/dev/null
grep -Eq ',2147483647,1.5,2048,,$' "$tmp/output.csv"
echo 'Profiler fixture checks passed.'
