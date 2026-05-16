#!/usr/bin/env bats
# Validates that the project's .zshrc is syntactically valid zsh.
# Uses `zsh -n` which parses but does not execute, so this test is safe to
# run on the host even when the rc references container-only tools.
# Skips if zsh is not installed or .zshrc has not been written yet.

ZSHRC_FILE="$BATS_TEST_DIRNAME/../../code/shell/.zshrc"

@test ".zshrc has valid zsh syntax" {
  command -v zsh >/dev/null 2>&1 || skip "zsh not installed on host"
  [ -f "$ZSHRC_FILE" ] || skip ".zshrc not present yet"
  run zsh -n "$ZSHRC_FILE"
  [ "$status" -eq 0 ]
}

@test ".zshrc is non-empty" {
  [ -f "$ZSHRC_FILE" ] || skip ".zshrc not present yet"
  [ -s "$ZSHRC_FILE" ]
}
