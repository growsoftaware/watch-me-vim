# =============================================================================
# .zshrc — interactive shell config for the `dev` user inside the container
# -----------------------------------------------------------------------------
# Design rules (see book/pt-BR/05-shell-zsh.md):
#   1. No oh-my-zsh / no prezto. Every line must be justifiable.
#   2. External integrations are guarded by `command -v`. Missing tool == no-op.
#   3. Scripts stay POSIX/bash; this file is *interactive* shell only.
# =============================================================================

# -----------------------------------------------------------------------------
# Locale & editor
# -----------------------------------------------------------------------------
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# Prefer nvim, fall back gracefully. Visual is what tools like git open for
# interactive edits; Editor is the generic fallback.
if command -v nvim >/dev/null 2>&1; then
  export EDITOR="nvim"
  export VISUAL="nvim"
elif command -v vim >/dev/null 2>&1; then
  export EDITOR="vim"
  export VISUAL="vim"
else
  export EDITOR="vi"
  export VISUAL="vi"
fi

# Pager defaults — quit-if-one-screen, case-insensitive search, raw colors.
export PAGER="less"
export LESS="-FRXi"

# -----------------------------------------------------------------------------
# PATH additions
# -----------------------------------------------------------------------------
# Prepend personal bin dirs only if they exist and aren't already in PATH.
# Order: ~/bin first (handcrafted scripts), then ~/.local/bin (pipx, cargo, etc).
typeset -U path PATH  # dedupe PATH automatically
for dir in "$HOME/bin" "$HOME/.local/bin"; do
  [[ -d "$dir" ]] && path=("$dir" $path)
done
export PATH

# -----------------------------------------------------------------------------
# History
# -----------------------------------------------------------------------------
# atuin (if installed) takes over Ctrl+R later in this file; the raw zsh
# history is still kept as a safety net.
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=50000          # commands kept in memory for the current session
SAVEHIST=50000          # commands written to HISTFILE

setopt APPEND_HISTORY        # append, don't overwrite, on shell exit
setopt INC_APPEND_HISTORY    # write each command as it runs, not just at exit
setopt SHARE_HISTORY         # share history across concurrent sessions
setopt HIST_IGNORE_DUPS      # don't record consecutive duplicates
setopt HIST_IGNORE_ALL_DUPS  # remove older duplicates when a new one is added
setopt HIST_IGNORE_SPACE     # commands starting with space are not recorded
setopt HIST_REDUCE_BLANKS    # collapse multiple spaces in stored commands
setopt HIST_VERIFY           # show `!!` substitutions before executing
setopt EXTENDED_HISTORY      # save timestamp + duration alongside each entry

# -----------------------------------------------------------------------------
# Shell options
# -----------------------------------------------------------------------------
setopt AUTO_CD               # bare directory name == `cd <dir>`
setopt AUTO_PUSHD            # cd pushes the old dir onto the stack
setopt PUSHD_IGNORE_DUPS     # don't push duplicate entries
setopt PUSHD_SILENT          # don't print the stack after pushd/popd
setopt INTERACTIVE_COMMENTS  # allow `# comments` on the prompt
setopt COMPLETE_IN_WORD      # complete from the cursor, not end-of-word
setopt ALWAYS_TO_END         # after completion, move cursor to end of word
setopt EXTENDED_GLOB         # enable advanced glob qualifiers like *(.om[1])
setopt NO_BEEP               # silence the terminal bell
setopt NOTIFY                # report background-job status immediately

# -----------------------------------------------------------------------------
# Completion
# -----------------------------------------------------------------------------
# Lazy-loadable but fine to init eagerly for an interactive shell. The -C flag
# skips the security check on the dump file (faster startup, safe in our
# single-user container).
autoload -Uz compinit
compinit -C

# Case-insensitive matching, then partial-word completion, then substring.
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select                       # arrow-key menu
zstyle ':completion:*' group-name ''                     # group by tag
zstyle ':completion:*:descriptions' format '%F{yellow}%d%f'
zstyle ':completion:*' verbose true

# -----------------------------------------------------------------------------
# Key bindings (emacs-style — most predictable for newcomers)
# -----------------------------------------------------------------------------
bindkey -e

# Incremental history search on Ctrl+R / Ctrl+S (atuin overrides Ctrl+R later
# when available; this is the fallback).
bindkey '^R' history-incremental-search-backward
bindkey '^S' history-incremental-search-forward

# Home / End / Delete — terminal sends different escapes depending on the
# terminfo entry; bind both common forms.
bindkey '^[[H'  beginning-of-line
bindkey '^[[F'  end-of-line
bindkey '^[[3~' delete-char

# -----------------------------------------------------------------------------
# Sourced extras — aliases and functions live in their own files for clarity
# -----------------------------------------------------------------------------
ZSH_CONFIG_DIR="${ZDOTDIR:-$HOME}"
[[ -f "${ZSH_CONFIG_DIR}/aliases.zsh"   ]] && source "${ZSH_CONFIG_DIR}/aliases.zsh"
[[ -f "${ZSH_CONFIG_DIR}/functions.zsh" ]] && source "${ZSH_CONFIG_DIR}/functions.zsh"

# -----------------------------------------------------------------------------
# External tool initialization — all guarded; missing tool == no-op
# -----------------------------------------------------------------------------

# starship — prompt (Rust, TOML-configured). Last so it owns the prompt.
# We init it *before* zoxide because zoxide doesn't touch the prompt.
if command -v starship >/dev/null 2>&1; then
  export STARSHIP_CONFIG="${STARSHIP_CONFIG:-${ZSH_CONFIG_DIR}/starship.toml}"
  eval "$(starship init zsh)"
fi

# zoxide — `cd` that learns. Exposes `z` (jump) and `zi` (interactive pick).
# We deliberately don't alias `cd=z`; learning happens by reaching for `z`.
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

# fzf — fuzzy finder. Provides Ctrl+T (files), Alt+C (cd), Ctrl+R (history).
# The Debian package drops keybindings + completion in /usr/share/doc/fzf.
if command -v fzf >/dev/null 2>&1; then
  for f in \
    /usr/share/doc/fzf/examples/key-bindings.zsh \
    /usr/share/doc/fzf/examples/completion.zsh \
    "$HOME/.fzf.zsh"; do
    [[ -f "$f" ]] && source "$f"
  done
  # Use fd / rg as the default source if available — respects .gitignore.
  if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
  fi
  export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border --info=inline'
fi

# atuin — magical shell history. Binds Ctrl+R by default; we keep the Up arrow
# bound to plain zsh history to avoid surprising newcomers.
if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init zsh --disable-up-arrow)"
fi

# -----------------------------------------------------------------------------
# Final touch — a single blank line between commands keeps the prompt readable.
# -----------------------------------------------------------------------------
precmd() { print -n "" }
