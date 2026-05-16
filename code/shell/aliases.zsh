# =============================================================================
# aliases.zsh — short, justifiable command aliases
# -----------------------------------------------------------------------------
# Rule of thumb (see book/pt-BR/05-shell-zsh.md):
#   - No alias unless it saves measurable keystrokes per day.
#   - No magic. If you can't remember what it expands to, it's dead furniture.
# =============================================================================

# -----------------------------------------------------------------------------
# Safety — confirm-on-overwrite for destructive ops
# -----------------------------------------------------------------------------
# Trade-off: "rm -i" is ergonomically heavier than plain rm, but it has saved
# more files than it has annoyed. We err on the side of caution. Power users
# can always reach for `command rm ...` (bypasses the alias) or `\rm`.
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# -----------------------------------------------------------------------------
# ls — prefer `eza` (modern Rust replacement) when available, else GNU coreutils
# -----------------------------------------------------------------------------
# eza supports git status, tree view, and icons (with a nerd font). When it's
# not installed, the plain `ls` aliases keep their POSIX semantics.
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --group-directories-first'
  alias ll='eza -lah --group-directories-first --git'
  alias la='eza -A  --group-directories-first'
  alias lt='eza --tree --level=2 --group-directories-first'
else
  alias ls='ls --color=auto'
  alias ll='ls -lah --color=auto'
  alias la='ls -A   --color=auto'
fi

# -----------------------------------------------------------------------------
# Directory navigation — `..` shortcuts up to four levels
# -----------------------------------------------------------------------------
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'

# -----------------------------------------------------------------------------
# Git — the only block big enough to justify a dedicated section
# -----------------------------------------------------------------------------
# Naming convention: `g` is git, two-letter aliases follow the canonical
# command's initials (gst = git status, gco = git checkout, etc).
alias g='git'
alias gst='git status'
alias gs='git status --short --branch'    # condensed status, fits one screen
alias gd='git diff'
alias gds='git diff --staged'
alias ga='git add'
alias gaa='git add --all'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gco='git checkout'
alias gcb='git checkout -b'                # new branch + switch
alias gb='git branch'
alias gbd='git branch -d'
alias gp='git push'
alias gpf='git push --force-with-lease'    # safer than --force
alias gl='git pull'
alias glog='git log --oneline --graph --decorate -20'
alias gfa='git fetch --all --prune'

# -----------------------------------------------------------------------------
# Misc productivity
# -----------------------------------------------------------------------------
# `cat` -> `bat` when available: syntax highlighting + paging, but the
# behavior is close enough that the alias rarely surprises.
if command -v bat >/dev/null 2>&1; then
  alias cat='bat --paging=never'
fi

# Grep with color by default. `grep -E` is the modern (POSIX) form of egrep.
alias grep='grep --color=auto'
alias egrep='grep -E --color=auto'
alias fgrep='grep -F --color=auto'

# Quick reload of the shell config — useful when iterating on .zshrc.
alias reload='exec zsh'

# Inspect the network / disk at a glance.
alias df='df -h'
alias du='du -h'
alias free='free -h'
