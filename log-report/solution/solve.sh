#!/bin/bash
# Solution script to parse /workspace/access.log and generate /workspace/report.json

LOG_FILE="/workspace/access.log"
OUTPUT_FILE="/workspace/report.json"

if [ ! -f "$LOG_FILE" ]; then
    echo "Error: $LOG_FILE not found." >&2
    exit 1
fi

# 1. Total requests
total_requests=$(wc -l < "$LOG_FILE" | tr -d ' ')

# 2. Extract counts by status codes using awk
# Status codes are usually the 9th field in combined log format
successful_requests=$(awk '$9 ~ /^2/ {count++} END {print count+0}' "$LOG_FILE")
client_errors=$(awk '$9 ~ /^4/ {count++} END {print count+0}' "$LOG_FILE")
server_errors=$(awk '$9 ~ /^5/ {count++} END {print count+0}' "$LOG_FILE")

# 3. Top 3 IPs (1st field in combined log format)
top_ips_json=$(awk '{print $1}' "$LOG_FILE" | sort | uniq -c | sort -rn | head -n 3 | awk '{print "\""$2"\""}' | paste -sd, - | sed 's/^/[/' | sed 's/$/]/')

# Fallback if no IPs found
if [ -z "$top_ips_json" ] || [ "$top_ips_json" = "[]" ]; then
    top_ips_json="[]"
fi

# 4. Generate report.json
cat <<EOF > "$OUTPUT_FILE"
{
  "total_requests": $total_requests,
  "successful_requests": $successful_requests,
  "client_errors": $client_errors,
  "server_errors": $server_errors,
  "top_ips": $top_ips_json
}
EOF

echo "Successfully wrote JSON report to $OUTPUT_FILE"
