# syntax=docker/dockerfile:1.7
#
# watch-me-vim devcontainer
# -------------------------
# Base: Debian 12 slim. Decision D2 (EPIC §15).
# A non-root user `dev` mirrors the host UID/GID so bind-mounted files keep
# the right ownership without chown gymnastics.
#
# Layers are intentionally split so APT (slow, cacheable) is separate from
# the curl-installed tools (mise, starship, neovim, etc.) which change more
# often.

FROM debian:12-slim

# ---------------------------------------------------------------------------
# Build-time arguments
# ---------------------------------------------------------------------------
# UID/GID default to 1000:1000 (typical first user on Pop!_OS / Ubuntu).
# The compose file should resolve these from the host so files written from
# inside the container land with host-correct ownership.
ARG USER_UID=1000
ARG USER_GID=1000
ARG USERNAME=dev

# ---------------------------------------------------------------------------
# Base environment
# ---------------------------------------------------------------------------
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8 \
    TZ=America/Sao_Paulo \
    PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin

# ---------------------------------------------------------------------------
# APT packages: essentials, shell, dev tools, Python build deps.
# Kept in a single RUN to share one APT cache layer and minimize image size.
# ---------------------------------------------------------------------------
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        # Essentials
        ca-certificates \
        curl \
        wget \
        gnupg \
        git \
        build-essential \
        pkg-config \
        unzip \
        sudo \
        locales \
        tzdata \
        # Shell
        zsh \
        # CLI tools
        tmux \
        ripgrep \
        fd-find \
        fzf \
        jq \
        htop \
        tree \
        less \
        man-db \
        # Python build deps (so `mise install python@...` can compile cleanly)
        libssl-dev \
        libreadline-dev \
        libsqlite3-dev \
        libffi-dev \
        liblzma-dev \
        zlib1g-dev \
        libbz2-dev \
        xz-utils \
 && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# Locales: en_US.UTF-8 (default) and pt_BR.UTF-8 (André's locale).
# ---------------------------------------------------------------------------
RUN sed -i 's/^# *\(en_US.UTF-8\)/\1/' /etc/locale.gen \
 && sed -i 's/^# *\(pt_BR.UTF-8\)/\1/' /etc/locale.gen \
 && locale-gen \
 && update-locale LANG=en_US.UTF-8

# ---------------------------------------------------------------------------
# Non-root user with passwordless sudo.
# Idempotent: if the GID/UID already exist (e.g. matching a base image user),
# we reuse them instead of failing the build.
# ---------------------------------------------------------------------------
RUN set -eux; \
    if ! getent group "${USER_GID}" >/dev/null; then \
        groupadd --gid "${USER_GID}" "${USERNAME}"; \
    fi; \
    if ! id -u "${USERNAME}" >/dev/null 2>&1; then \
        useradd --uid "${USER_UID}" --gid "${USER_GID}" \
                --create-home --home-dir "/home/${USERNAME}" \
                --shell /usr/bin/zsh "${USERNAME}"; \
    fi; \
    echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/${USERNAME}"; \
    chmod 0440 "/etc/sudoers.d/${USERNAME}"; \
    mkdir -p "/home/${USERNAME}/dev" "/home/${USERNAME}/.local/bin"; \
    chown -R "${USER_UID}:${USER_GID}" "/home/${USERNAME}"

# Debian ships `fdfind` instead of `fd`; the alias keeps muscle memory.
RUN ln -sf "$(command -v fdfind)" /usr/local/bin/fd

# ---------------------------------------------------------------------------
# Tooling installed via vendor scripts / tarballs.
# Kept in a single layer to keep the cache hit-rate predictable while staying
# separate from APT layer above. Each tool's source is the official channel.
# ---------------------------------------------------------------------------
# Versions are pinned where it matters (neovim nightly is fetched fresh).
ARG NVIM_VERSION=nightly
ARG LAZYGIT_VERSION=0.44.1

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$arch" in \
        amd64) nvim_arch="linux-x86_64"; lg_arch="Linux_x86_64" ;; \
        arm64) nvim_arch="linux-arm64";  lg_arch="Linux_arm64"  ;; \
        *) echo "unsupported arch: $arch" >&2; exit 1 ;; \
    esac; \
    \
    # Neovim (nightly tarball, official release).
    curl -fsSL -o /tmp/nvim.tar.gz \
        "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-${nvim_arch}.tar.gz"; \
    mkdir -p /opt/nvim; \
    tar -xzf /tmp/nvim.tar.gz -C /opt/nvim --strip-components=1; \
    ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim; \
    rm /tmp/nvim.tar.gz; \
    \
    # Lazygit.
    curl -fsSL -o /tmp/lazygit.tar.gz \
        "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_${lg_arch}.tar.gz"; \
    tar -xzf /tmp/lazygit.tar.gz -C /usr/local/bin lazygit; \
    rm /tmp/lazygit.tar.gz; \
    \
    # Starship prompt (D1).
    curl -fsSL https://starship.rs/install.sh | sh -s -- --yes --bin-dir /usr/local/bin; \
    \
    # Zoxide (D1).
    curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh \
        | bash -s -- --bin-dir /usr/local/bin; \
    \
    # Atuin (D1).
    curl -fsSL https://github.com/atuinsh/atuin/releases/latest/download/atuin-installer.sh \
        | sh -s -- --no-modify-path; \
    if [ -f /root/.atuin/bin/atuin ]; then \
        mv /root/.atuin/bin/atuin /usr/local/bin/atuin; \
        rm -rf /root/.atuin; \
    fi

# ---------------------------------------------------------------------------
# Switch to non-root user for everything that follows.
# mise (D3) is installed under the user's home so it tracks per-user state.
# ---------------------------------------------------------------------------
USER ${USERNAME}
ENV HOME=/home/${USERNAME}
WORKDIR /home/${USERNAME}/dev

# mise — toolchain manager (D3). Installs to ~/.local/bin/mise.
RUN curl -fsSL https://mise.run | sh

# Minimal shell bootstrap so the first `zsh` doesn't sit on a bare prompt.
# Real configs come from the mounted `~/dev/watch-me-vim/code/shell` later.
RUN { \
        echo '# minimal bootstrap — replaced by mounted config'; \
        echo 'export PATH="$HOME/.local/bin:$PATH"'; \
        echo 'command -v starship >/dev/null && eval "$(starship init zsh)"'; \
        echo 'command -v zoxide   >/dev/null && eval "$(zoxide init zsh)"'; \
        echo 'command -v atuin    >/dev/null && eval "$(atuin init zsh --disable-up-arrow)"'; \
        echo 'command -v mise     >/dev/null && eval "$(mise activate zsh)"'; \
    } > "$HOME/.zshrc"

# ---------------------------------------------------------------------------
# Runtime
# ---------------------------------------------------------------------------
CMD ["zsh"]
