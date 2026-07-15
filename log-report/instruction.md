# Parse Access Log to JSON Report

Your task is to write a script that parses an Apache-style web server access log, extracts specific traffic metrics, and writes them to a structured JSON report.

## Requirements

1. Write a script or command to parse the log file located at `/workspace/access.log`.
2. Generate a JSON report and save it exactly to `/workspace/report.json`.
3. The generated JSON file must match the schema and values outlined below.

## JSON Schema & Output Format

The output `/workspace/report.json` must contain the following keys with their respective calculations:

*   `total_requests` (integer): The total number of request lines in the log file.
*   `successful_requests` (integer): The number of requests that returned a `2xx` status code (e.g., 200-299).
*   `client_errors` (integer): The number of requests that returned a `4xx` status code (e.g., 400-499).
*   `server_errors` (integer): The number of requests that returned a `5xx` status code (e.g., 500-599).
*   `top_ips` (array of strings): The top 3 most frequent client IP addresses, ordered from most frequent to least frequent.

### Example Output Structure
```json
{
  "total_requests": 1500,
  "successful_requests": 1250,
  "client_errors": 45,
  "server_errors": 5,
  "top_ips": [
    "192.168.1.50",
    "10.0.0.12",
    "172.16.0.5"
  ]
}

Success Criteria
For this task to be marked as successful, the following must be true:

The file /workspace/report.json must exist upon task completion.

The file must contain valid JSON.

The values for total_requests, successful_requests, client_errors, and server_errors must exactly match the expected ground-truth counts calculated from /workspace/access.log.

The top_ips array must contain exactly the top 3 most frequent IPs in the correct descending order of frequency.


---

#### **`log-report/environment/Dockerfile`**
*Fixes the unpinned base image and removes references that leak the solution into the environment:*
```dockerfile
# FIX: Pinned base image for reproducibility
FROM ubuntu:24.04@sha256:72297848456d5d37d1262630108ab308d3e9ec7ed1c3286a32fc09856004cc22

# Avoid interactive prompts during build
ENV DEBIAN_FRONTEND=noninteractive

# Install core dependencies needed for processing JSON and logs
RUN apt-get update && apt-get install -y \
    curl \
    jq \
    awk \
    grep \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

# Setup directories for execution
RUN mkdir -p /logs/verifier

# NOTE: We do NOT copy or leak solution/solve.sh into this image! 
# (This keeps the environment clean for the agent)
