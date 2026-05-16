#!/usr/bin/env bats
# Smoke tests for the wmv-dev container image.
# Each test skips gracefully when prerequisites are missing, so the spec
# stays green in early milestones (when no image exists yet) and starts
# providing real signal as soon as the image is built.

setup_file() {
  load helpers
}

setup() {
  load helpers
}

@test "docker daemon is reachable" {
  skip_if_no_docker
  run docker info
  [ "$status" -eq 0 ]
}

@test "wmv-dev image is present (skip if not built yet)" {
  skip_if_no_docker
  skip_if_no_wmv_image
  run docker image inspect wmv-dev
  [ "$status" -eq 0 ]
}

@test "zsh exists inside wmv-dev image" {
  skip_if_no_docker
  skip_if_no_wmv_image
  run docker run --rm wmv-dev which zsh
  [ "$status" -eq 0 ]
  [[ "$output" =~ zsh$ ]]
}

@test "nvim exists inside wmv-dev image" {
  skip_if_no_docker
  skip_if_no_wmv_image
  run docker run --rm wmv-dev which nvim
  [ "$status" -eq 0 ]
  [[ "$output" =~ nvim$ ]]
}

@test "tmux exists inside wmv-dev image" {
  skip_if_no_docker
  skip_if_no_wmv_image
  run docker run --rm wmv-dev which tmux
  [ "$status" -eq 0 ]
  [[ "$output" =~ tmux$ ]]
}
