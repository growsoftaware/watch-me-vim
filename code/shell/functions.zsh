# =============================================================================
# functions.zsh — small, focused helper functions
# -----------------------------------------------------------------------------
# Rule of thumb: a function lives here when it needs arguments, control flow,
# or composition that a one-line alias can't express. Keep each one short and
# self-documenting; no helper should exceed ~20 lines.
# =============================================================================

# -----------------------------------------------------------------------------
# mkcd — make a directory (with parents) and immediately step into it
# -----------------------------------------------------------------------------
# Usage: mkcd path/to/new/dir
mkcd() {
  if [[ -z "$1" ]]; then
    print -u2 "mkcd: missing directory name"
    return 1
  fi
  mkdir -p -- "$1" && cd -- "$1"
}

# -----------------------------------------------------------------------------
# extract — unpack almost any archive without remembering the right flags
# -----------------------------------------------------------------------------
# Usage: extract file.tar.gz
#        extract file.zip
extract() {
  if [[ -z "$1" ]]; then
    print -u2 "extract: missing archive path"
    return 1
  fi
  if [[ ! -f "$1" ]]; then
    print -u2 "extract: '$1' is not a regular file"
    return 1
  fi

  case "$1" in
    *.tar.bz2|*.tbz2) tar -xjf  -- "$1" ;;
    *.tar.gz |*.tgz)  tar -xzf  -- "$1" ;;
    *.tar.xz |*.txz)  tar -xJf  -- "$1" ;;
    *.tar.zst)        tar --zstd -xf -- "$1" ;;
    *.tar)            tar -xf   -- "$1" ;;
    *.bz2)            bunzip2   -- "$1" ;;
    *.gz)             gunzip    -- "$1" ;;
    *.xz)             unxz      -- "$1" ;;
    *.zst)            unzstd    -- "$1" ;;
    *.zip|*.jar)      unzip     -- "$1" ;;
    *.7z)             7z x         "$1" ;;
    *.rar)            unrar x      "$1" ;;
    *)
      print -u2 "extract: don't know how to handle '$1'"
      return 1
      ;;
  esac
}

# -----------------------------------------------------------------------------
# ports — list every TCP/UDP socket currently in LISTEN state
# -----------------------------------------------------------------------------
# Usage: ports
# Why `ss` over `netstat`: ss ships with iproute2 (modern, default on Debian).
ports() {
  if command -v ss >/dev/null 2>&1; then
    ss -tulpn | grep -i LISTEN
  elif command -v netstat >/dev/null 2>&1; then
    netstat -tulpn | grep -i LISTEN
  else
    print -u2 "ports: neither ss nor netstat is available"
    return 1
  fi
}

# -----------------------------------------------------------------------------
# gitignore — fetch a .gitignore template from gitignore.io
# -----------------------------------------------------------------------------
# Usage: gitignore python,node,macos > .gitignore
gitignore() {
  if [[ -z "$1" ]]; then
    print -u2 "gitignore: usage: gitignore <lang1,lang2,...>"
    print -u2 "       try:   gitignore list   # shows available templates"
    return 1
  fi
  if ! command -v curl >/dev/null 2>&1; then
    print -u2 "gitignore: curl is required"
    return 1
  fi
  curl -fsSL "https://www.toptal.com/developers/gitignore/api/$1"
}

# -----------------------------------------------------------------------------
# weather — quick console weather report from wttr.in
# -----------------------------------------------------------------------------
# Usage: weather            (auto-detect by IP)
#        weather Sao+Paulo  (explicit location)
weather() {
  local loc="${1:-}"
  if ! command -v curl >/dev/null 2>&1; then
    print -u2 "weather: curl is required"
    return 1
  fi
  curl -fsSL "https://wttr.in/${loc}?format=3"
}

# -----------------------------------------------------------------------------
# path — print $PATH one entry per line (much easier to read than $PATH)
# -----------------------------------------------------------------------------
path() {
  print -l -- $path
}
