#!/usr/bin/env bash
# install-ghostty.sh — install Ghostty terminal via flatpak (user scope)
#
# Why flatpak --user:
#   - No sudo required (user-scoped install lives under ~/.local/share/flatpak)
#   - Sandboxed, easy to remove, easy to update
#   - Avoids building from source with Zig for the first iteration
#
# This script is idempotent: re-running it updates an existing install instead
# of failing.

set -euo pipefail

APP_ID="com.mitchellh.ghostty"
REMOTE_NAME="flathub"
REMOTE_URL="https://flathub.org/repo/flathub.flatpakrepo"

log()  { printf '[install-ghostty] %s\n' "$*"; }
fail() { printf '[install-ghostty] ERROR: %s\n' "$*" >&2; exit 1; }

# 1. Pre-flight: flatpak must be available on PATH.
if ! command -v flatpak >/dev/null 2>&1; then
    fail "flatpak is not installed. Install it first: sudo apt install flatpak"
fi
log "flatpak found: $(flatpak --version)"

# 2. Ensure the flathub remote exists at the --user scope.
#    There is also a system-scoped flathub on this machine; we explicitly
#    pin to --user to avoid ambiguity and to keep the install non-destructive.
log "Ensuring flathub remote exists at --user scope..."
flatpak remote-add --user --if-not-exists "$REMOTE_NAME" "$REMOTE_URL"

# 3. Install or update Ghostty.
if flatpak --user info "$APP_ID" >/dev/null 2>&1; then
    log "$APP_ID already installed at --user scope. Updating..."
    flatpak update --user --assumeyes "$APP_ID"
else
    log "Installing $APP_ID from $REMOTE_NAME (--user)..."
    flatpak install --user --assumeyes "$REMOTE_NAME" "$APP_ID"
fi

# 4. Smoke-test: try a few invocation forms. Ghostty's CLI surface has
#    changed across versions, so we try the most common ones and accept
#    the first that exits 0.
log "Smoke-testing the installed app..."
SMOKE_OK=0
for args in "--version" "+version" "--help"; do
    # shellcheck disable=SC2086
    if flatpak run "$APP_ID" $args >/dev/null 2>&1; then
        log "Smoke test passed with: flatpak run $APP_ID $args"
        SMOKE_OK=1
        break
    fi
done
if [ "$SMOKE_OK" -eq 0 ]; then
    log "WARNING: no known CLI flag returned 0. The GUI binary may still work."
fi

# 5. Final report.
log "Done. To launch Ghostty from a terminal, run:"
log "    flatpak run $APP_ID"
log ""
log "Suggested alias for your shell rc (e.g. ~/.zshrc):"
log "    alias ghostty=\"flatpak run $APP_ID\""
