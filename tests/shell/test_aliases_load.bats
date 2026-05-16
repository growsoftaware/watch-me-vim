#!/usr/bin/env bats
# Validates that the project's aliases.zsh can be sourced from a clean zsh
# and that the canonical aliases (starting with `g` -> `git`) are exported.
# Skips if zsh is not installed on the host or if aliases.zsh does not yet
# exist (allows running this spec before Agent D has written shell configs).

ALIASES_FILE="$BATS_TEST_DIRNAME/../../code/shell/aliases.zsh"

@test "aliases.zsh sources without error in zsh" {
  command -v zsh >/dev/null 2>&1 || skip "zsh not installed on host"
  [ -f "$ALIASES_FILE" ] || skip "aliases.zsh not present yet"
  run zsh -c "source $ALIASES_FILE"
  [ "$status" -eq 0 ]
}

@test "alias 'g' is defined after sourcing aliases.zsh" {
  command -v zsh >/dev/null 2>&1 || skip "zsh not installed on host"
  [ -f "$ALIASES_FILE" ] || skip "aliases.zsh not present yet"
  run zsh -c "source $ALIASES_FILE && alias g"
  [ "$status" -eq 0 ]
  [[ "$output" =~ git ]]
}

@test "alias 'g' expands to git" {
  command -v zsh >/dev/null 2>&1 || skip "zsh not installed on host"
  [ -f "$ALIASES_FILE" ] || skip "aliases.zsh not present yet"
  run zsh -c "source $ALIASES_FILE && alias g"
  [ "$status" -eq 0 ]
  # Accept any form: `g=git`, `g='git'`, `g='git '`, etc.
  [[ "$output" =~ ^g=\'?git ]]
}
