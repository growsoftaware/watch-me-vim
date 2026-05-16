#!/usr/bin/env bash
# Shared helpers for bats container specs.
# Source this from each .bats file with:
#   load helpers
# or:
#   . "$BATS_TEST_DIRNAME/helpers.bash"

# Skip the current test if Docker is unavailable on this host
# (binary missing, daemon down, or current user has no permission).
skip_if_no_docker() {
  if ! command -v docker >/dev/null 2>&1; then
    skip "docker binary not found"
  fi
  if ! docker info >/dev/null 2>&1; then
    skip "docker daemon not reachable"
  fi
}

# Skip if the wmv-dev image is not present locally yet.
# Agent that builds the image must tag it as wmv-dev:latest.
skip_if_no_wmv_image() {
  if ! docker image inspect wmv-dev >/dev/null 2>&1; then
    skip "wmv-dev image not built yet"
  fi
}
