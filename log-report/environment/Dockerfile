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
