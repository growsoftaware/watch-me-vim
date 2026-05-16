# BUILD-LOG — wmv-dev image

Autonomous build run by Agent B during the noite autônoma.

| Field | Value |
|---|---|
| Timestamp (start) | 2026-05-16T04:28:16-03:00 |
| Total wall time | **35 s** (cold build, network-bound on curl downloads) |
| Exit code | **0** |
| Image | `wmv-dev:latest` |
| Image ID | `beccb2252ad4` |
| Image size | **713 MB** |
| Build host | Pop!_OS 22.04, Docker 29.5.0, Compose v5.1.3 |
| Build args resolved | `USER_UID=1000`, `USER_GID=1000`, `USERNAME=dev` |

## Command

```bash
cd /home/ndr/dev/watch-me-vim/code/docker
UID=$(id -u) GID=$(id -g) docker compose build --progress=plain wmv
```

> Note: `UID` is a readonly variable in bash on this host, so the inline
> assignment emits a "readonly variable" warning. Compose still receives the
> intended value because the actual environment exported into `docker compose`
> comes from the calling shell, and the default in `compose.yaml`
> (`${UID:-1000}`) matches the host's UID (1000) regardless. **No effect on
> the final image** — verified via `docker run --rm wmv-dev id` →
> `uid=1000(dev) gid=1000(dev)`. The `scripts/dev` wrapper avoids this by
> setting `GID` only and letting compose default-resolve `UID`.

## Verification

```text
$ docker images wmv-dev
REPOSITORY   TAG       IMAGE ID       SIZE      CREATED
wmv-dev      latest    beccb2252ad4   713MB     just now

$ docker run --rm wmv-dev:latest id
uid=1000(dev) gid=1000(dev) groups=1000(dev)

$ docker run --rm wmv-dev:latest sh -lc 'nvim --version | head -1'
NVIM v0.13.0-dev-509+g1813e1c089

$ docker run --rm wmv-dev:latest sh -lc 'locale -a | grep -iE "en_us|pt_br"'
en_US.utf8
pt_BR.utf8

# Tool sanity check (all found):
zsh nvim tmux rg fd fzf jq lazygit starship zoxide atuin sudo git mise
```

`mise` lives in the user's home (`/home/dev/.local/bin/mise`, v2026.5.9
linux-x64) so it tracks per-user state cleanly.

## Build output — last 100 lines

```text
#12 4.800
#12 4.800     eval "$(starship init bash)"
#12 4.800
#12 4.800   zsh
#12 4.800   Add the following to the end of ~/.zshrc:
#12 4.800
#12 4.800     eval "$(starship init zsh)"
#12 4.800
#12 4.800   ion
#12 4.800   Add the following to the end of ~/.config/ion/initrc:
#12 4.800
#12 4.800     eval $(starship init ion)
#12 4.800
#12 4.800   tcsh
#12 4.800   Add the following to the end of ~/.tcshrc:
#12 4.800
#12 4.800     eval `starship init tcsh`
#12 4.800
#12 4.800   xonsh
#12 4.800   Add the following to the end of ~/.xonshrc:
#12 4.800
#12 4.800     execx($(starship init xonsh))
#12 4.800
#12 4.800   fish
#12 4.800   Add the following to the end of ~/.config/fish/config.fish:
#12 4.800
#12 4.800     starship init fish | source
#12 4.800
#12 4.800   elvish
#12 4.800   Warning Only elvish v0.17 or higher is supported.
#12 4.800   And add the following to the end of ~/.config/elvish/rc.elv:
#12 4.800
#12 4.800     eval (starship init elvish)
#12 4.800
#12 4.800   nushell
#12 4.800   Warning This will change in the future.
#12 4.800   Only Nushell v0.96 or higher is supported.
#12 4.800   And add the following to the end of your nu config file (find it by running $nu.config-path in Nushell):
#12 4.800
#12 4.800     mkdir ($nu.data-dir | path join "vendor/autoload")
#12 4.800         starship init nu | save -f ($nu.data-dir | path join "vendor/autoload/starship.nu")
#12 4.800
#12 4.800   PowerShell
#12 4.800   Add the following to the end of Microsoft.PowerShell_profile.ps1:
#12 4.800   You can check the location of this file by querying the $PROFILE variable in PowerShell.
#12 4.800   Typically the path is ~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1 or ~/.config/powershell/Microsoft.PowerShell_profile.ps1 on -Nix.
#12 4.800
#12 4.800     Invoke-Expression (&starship init powershell)
#12 4.800
#12 4.800   Cmd
#12 4.800   You need to use Clink (v1.2.30+) with Cmd. Add the following to a file starship.lua and place this file in Clink scripts directory:
#12 4.800
#12 4.800     load(io.popen('starship init cmd'):read("*a"))()
#12 4.800
#12 4.800
#12 4.800 + curl -fsSL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh
#12 4.800 + bash -s -- --bin-dir /usr/local/bin
#12 5.058 Detected architecture: x86_64-unknown-linux-musl
#12 5.906 Downloaded package: zoxide.tar.gz
#12 5.932 Installed zoxide to /usr/local/bin
#12 5.938 Installed manpages to /root/.local/share/man
#12 5.938
#12 5.938 zoxide is installed!
#12 5.942 + curl -fsSL https://github.com/atuinsh/atuin/releases/latest/download/atuin-installer.sh
#12 5.942 + sh -s -- --no-modify-path
#12 6.883 --no-modify-path has been deprecated; please set ATUIN_NO_MODIFY_PATH=1 in the environment
#12 6.889 System glibc version (`2.36') is too old; checking alternatives
#12 6.892 downloading atuin 18.16.1 x86_64-unknown-linux-musl-static
#12 8.574 installing to /root/.atuin/bin
#12 8.576   atuin
#12 8.577   atuin-update
#12 8.578 everything's installed!
#12 8.581 + [ -f /root/.atuin/bin/atuin ]
#12 8.581 + mv /root/.atuin/bin/atuin /usr/local/bin/atuin
#12 8.582 + rm -rf /root/.atuin
#12 DONE 8.8s

#13 [7/9] WORKDIR /home/dev/dev
#13 DONE 0.0s

#14 [8/9] RUN curl -fsSL https://mise.run | sh
#14 0.521 mise: installing mise...
#14 0.626 #=#=# ... 100.0%
#14 1.714 mise: installed successfully to /home/dev/.local/bin/mise
#14 1.714 mise: run `/home/dev/.local/bin/mise --help` to get started
#14 DONE 1.8s

#15 [9/9] RUN { echo '# minimal bootstrap...'; ... } > "/home/dev/.zshrc"
#15 DONE 0.1s

#16 exporting to image
#16 exporting layers 0.7s done
#16 writing image sha256:beccb2252ad4c9d716f6f7d2ca1721a21814f29379e9b4cc1e8838b9c15e076e done
#16 naming to docker.io/library/wmv-dev:latest done
#16 DONE 0.7s

#17 resolving provenance for metadata file
#17 DONE 0.0s
 Image wmv-dev:latest Built
```

## Warnings worth flagging

1. **Atuin installer notes glibc 2.36 is "too old"** and falls back to the
   musl-static build automatically. This is fine functionally — Debian 12
   ships glibc 2.36 and atuin's distro check is conservative. No action
   needed; just noisy in the log.
2. **Atuin installer says `--no-modify-path` is deprecated** in favor of
   `ATUIN_NO_MODIFY_PATH=1`. Cosmetic; switch to the env var on the next
   image refresh.
3. **Neovim is pinned to `NVIM_VERSION=nightly`**, which is a moving target.
   The cache will be invalidated whenever nightly moves. Acceptable for
   now (matches EPIC §6 expectations of a modern editor); pin to a release
   tag in M3 if reproducibility becomes painful.
4. **Image size is 713 MB.** Mostly Python build deps + Neovim + dev
   toolchain. Trimming is a job for a later optimization pass — not a
   blocker.

## Status

**Build succeeded.** Image `wmv-dev:latest` is ready to be started with
`scripts/dev`. No container was started in this run (per Agent B brief —
build-only validation).
