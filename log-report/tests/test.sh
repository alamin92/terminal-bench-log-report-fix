#!/bin/bash
# Verifier script for log-report task

REWARD_FILE="/logs/verifier/reward.txt"
CTRF_FILE="/logs/verifier/ctrf.json"
AGENT_REPORT="/workspace/report.json"
LOG_FILE="/workspace/access.log"

# Setup output folders
mkdir -p /logs/verifier

write_failure() {
    local msg="$1"
    echo "0.0" > "$REWARD_FILE"
    cat <<EOF > "$CTRF_FILE"
{
  "results": {
    "tool": { "name": "harbor-verifier" },
    "summary": { "tests": 1, "passed": 0, "failed": 1, "pending": 0, "skipped": 0 },
    "tests": [
      {
        "name": "Verify JSON Report Values and Schema",
        "status": "failed",
        "duration": 0,
        "failureMessage": "$msg"
      }
    ]
  }
}
EOF
    echo "Verification Failed: $msg"
    exit 0
}

write_success() {
    echo "1.0" > "$REWARD_FILE"
    cat <<EOF > "$CTRF_FILE"
{
  "results": {
    "tool": { "name": "harbor-verifier" },
    "summary": { "tests": 1, "passed": 1, "failed": 0, "pending": 0, "skipped": 0 },
    "tests": [
      {
        "name": "Verify JSON Report Values and Schema",
        "status": "passed",
        "duration": 0
      }
    ]
  }
}
EOF
    echo "Verification Passed Successfully!"
    exit 0
}

# 1. Check if the output file actually exists
if [ ! -f "$AGENT_REPORT" ]; then
    write_failure "Required output file /workspace/report.json does not exist."
fi

# 2. Check if the output file is valid JSON
if ! jq empty "$AGENT_REPORT" 2>/dev/null; then
    write_failure "The file /workspace/report.json is not valid JSON."
fi

# 3. Calculate Ground Truth values from the log
expected_total=$(wc -l < "$LOG_FILE" | tr -d ' ')
expected_success=$(awk '$9 ~ /^2/ {count++} END {print count+0}' "$LOG_FILE")
expected_client_err=$(awk '$9 ~ /^4/ {count++} END {print count+0}' "$LOG_FILE")
expected_server_err=$(awk '$9 ~ /^5/ {count++} END {print count+0}' "$LOG_FILE")
expected_ips_raw=$(awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -n 3 | awk '{print $2}' | tr '\n' ' ' | xargs)

# 4. Extract Agent Values
agent_total=$(jq -r '.total_requests' "$AGENT_REPORT" 2>/dev/null)
agent_success=$(jq -r '.successful_requests' "$AGENT_REPORT" 2>/dev/null)
agent_client_err=$(jq -r '.client_errors' "$AGENT_REPORT" 2>/dev/null)
agent_server_err=$(jq -r '.server_errors' "$AGENT_REPORT" 2>/dev/null)
agent_ips_raw=$(jq -r '.top_ips[]' "$AGENT_REPORT" 2>/dev/null | tr '\n' ' ' | xargs)

# 5. Assert values match
if [ "$expected_total" != "$agent_total" ]; then
    write_failure "Value mismatch for total_requests. Expected $expected_total, got $agent_total."
fi

if [ "$expected_success" != "$agent_success" ]; then
    write_failure "Value mismatch for successful_requests. Expected $expected_success, got $agent_success."
fi

if [ "$expected_client_err" != "$agent_client_err" ]; then
    write_failure "Value mismatch for client_errors. Expected $expected_client_err, got $agent_client_err."
fi

if [ "$expected_server_err" != "$agent_server_err" ]; then
    write_failure "Value mismatch for server_errors. Expected $expected_server_err, got $agent_server_err."
fi

if [ "$expected_ips_raw" != "$agent_ips_raw" ]; then
    write_failure "IP list mismatch for top_ips. Expected: [$expected_ips_raw], got: [$agent_ips_raw]."
fi

# Everything matched!
write_success
