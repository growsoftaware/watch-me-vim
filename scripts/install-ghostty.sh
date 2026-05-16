#!/usr/bin/env bash
# install-ghostty.sh — install Ghostty terminal on Linux
#
# Strategy: snap as primary, with reasoning documented inline.
#
# Why snap (and not flatpak):
#   - Flathub has no Ghostty package as of 2026-05 (verified empirically;
#     see code/ghostty/INSTALL-LOG.md for the failed flatpak attempt).
#   - The official Linux distribution path documented by upstream is
#     build-from-source via Zig, which has steep dependency surface.
#   - There IS a verified Canonical-published snap by Ken VanDine
#     (https://snapcraft.io/ghostty), license MIT (same as upstream),
#     contact pointing at ghostty-org/ghostty discussions, with active
#     edge channel that follows upstream main. This is the pragmatic
#     middle ground: not build-from-source pain, not unofficial mirror.
#
# Why classic confinement:
#   - Terminal emulators need access to user files, /usr, /etc, /dev/pts,
#     fonts, keyring, etc. Strict confinement would break the use case.
#
# This script is idempotent: re-running it refreshes an existing install
# instead of failing. Requires sudo (snap install is system-wide).

set -euo pipefail

SNAP_NAME="ghostty"
CHANNEL="${GHOSTTY_CHANNEL:-stable}"

log()  { printf '[install-ghostty] %s\n' "$*"; }
fail() { printf '[install-ghostty] ERROR: %s\n' "$*" >&2; exit 1; }

# 1. Pre-flight: snap must be available.
if ! command -v snap >/dev/null 2>&1; then
    fail "snap is not installed. On Ubuntu/Pop!_OS run: sudo apt install snapd"
fi
log "snap found: $(snap version | head -1)"

# 2. Pre-flight: sudo must be usable (snap install is system-wide).
if ! sudo -n true 2>/dev/null; then
    log "Note: sudo will prompt for password (snap install needs root)."
fi

# 3. Install (or refresh if already installed).
if snap list ghostty >/dev/null 2>&1; then
    log "$SNAP_NAME already installed. Refreshing..."
    sudo snap refresh "$SNAP_NAME" --channel="$CHANNEL" --classic
else
    log "Installing $SNAP_NAME (channel=$CHANNEL, classic confinement)..."
    sudo snap install "$SNAP_NAME" --channel="$CHANNEL" --classic
fi

# 4. Smoke-test.
log "Smoke-testing..."
if ! command -v ghostty >/dev/null 2>&1; then
    fail "ghostty binary not on PATH after install. Expected /snap/bin/ghostty."
fi
log "ghostty path: $(command -v ghostty)"
log "ghostty version: $(ghostty --version | head -1)"

# 5. Final report.
log ""
log "Done. To launch Ghostty:"
log "    ghostty                  # opens a new window"
log ""
log "Config file location (will be created on first run if missing):"
log "    ~/.config/ghostty/config"
log ""
log "Repository config to symlink (recommended):"
log "    mkdir -p ~/.config/ghostty"
log "    ln -sf \"\$(pwd)/code/ghostty/config\" ~/.config/ghostty/config"
log ""
log "To use the 'edge' channel (newer, less tested):"
log "    GHOSTTY_CHANNEL=edge bash scripts/install-ghostty.sh"
