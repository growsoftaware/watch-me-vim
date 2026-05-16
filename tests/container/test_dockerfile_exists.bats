#!/usr/bin/env bats
# Smoke test: project structure for the container layer.
# Verifies that the Docker build context (Dockerfile + compose.yaml) exists
# at the canonical location, so other agents and the CI can rely on it.

@test "Dockerfile exists at code/docker/Dockerfile" {
  [ -f "$BATS_TEST_DIRNAME/../../code/docker/Dockerfile" ]
}

@test "compose.yaml exists at code/docker/compose.yaml" {
  [ -f "$BATS_TEST_DIRNAME/../../code/docker/compose.yaml" ]
}

@test "Dockerfile is non-empty" {
  local f="$BATS_TEST_DIRNAME/../../code/docker/Dockerfile"
  [ -s "$f" ]
}

@test "compose.yaml is non-empty" {
  local f="$BATS_TEST_DIRNAME/../../code/docker/compose.yaml"
  [ -s "$f" ]
}
