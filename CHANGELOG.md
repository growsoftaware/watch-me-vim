# Changelog

All notable changes to watch-me-vim. Format inspired by [Keep a Changelog](https://keepachangelog.com).

## [Unreleased]

### Added
- Initial repository structure (EPIC.md v0.3, README bilíngue, licenças MIT + CC BY-SA 4.0, .gitignore, .editorconfig).
- Book chapters 1–5 (Manifesto, Arquitetura, Pop!_OS X11, Ghostty, Shell zsh) — drafts pendentes de revisão.
- Devcontainer base (Dockerfile, compose.yaml, dev wrapper) — Debian 12 slim, user `dev` UID 1000.
- Ghostty install script (flatpak --user).
- Shell configs (zsh + starship + zoxide + fzf + atuin scaffolding).
- TDD scaffolding (bats specs em container/shell, plenary stub).

### Decided
- v0.2 (2026-05-16): Manifesto reposicionado de "100% opensource zero assinatura" para "opensource-first com APIs comerciais como amplificador". Decisões D1, D2, D4, D10 fechadas.
- v0.3 (2026-05-16): Decisões D3, D5, D6, D7, D8, D9 fechadas. Apenas D11 (secrets) pendente.

### Pending
- D11 — secrets management (likely .env simples → sops na M6).
- Validação humana de todos os artefatos da noite autônoma.
- Capítulos 6+ a escrever.
