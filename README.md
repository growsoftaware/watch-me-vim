# watch-me-vim

> Um ambiente de desenvolvimento estado-da-arte, construído do zero, em pair-coding, e documentado como um livro em capítulos — em português. Código e comentários em inglês.

[![License: MIT](https://img.shields.io/badge/Code-MIT-blue.svg)](LICENSE)
[![License: CC BY-SA 4.0](https://img.shields.io/badge/Content-CC%20BY--SA%204.0-lightgrey.svg)](LICENSE-content)
[![Status](https://img.shields.io/badge/status-draft%20v0.3-orange.svg)](EPIC.md)

## 🇧🇷 Sobre

`watch-me-vim` é três coisas ao mesmo tempo:

1. **Um ambiente de desenvolvimento real** — usado no dia-a-dia pelo autor.
2. **Um livro/blog em capítulos** — cada decisão técnica vira um post publicável.
3. **Um repositório de referência** — outros devs clonam, leem, adaptam.

### A tese

- O terminal (**Ghostty**) roda no host com aceleração GPU.
- Tudo mais — shell (zsh), tmux, Neovim, toolchains, LSPs — vive num **devcontainer Docker** (Debian 12 slim), reproduzível.
- A **IA é híbrida**: APIs comerciais (Claude, ChatGPT) como **default** pra pair-coding diário; Ollama com modelos open-weight rodando localmente na GPU como **fallback offline / privacidade**.
- **Toda config tem teste** — TDD do próprio ambiente, em 4 camadas (container, shell, nvim, workflow E2E).
- Cada decisão técnica vira **um capítulo**. Sem capítulo, sem merge.

### Estado atual

🚧 **Em construção ativa.** Veja [`EPIC.md`](EPIC.md) pro plano mestre e [`book/pt-BR/`](book/pt-BR/) pros capítulos já escritos.

### Como começar (preview, ainda não validado)

```bash
git clone https://github.com/growsoftaware/watch-me-vim ~/dev/watch-me-vim
cd ~/dev/watch-me-vim

# 1. Instalar Ghostty no host
bash scripts/install-ghostty.sh

# 2. Subir o devcontainer
bash scripts/dev

# 3. (opcional) configurar APIs de IA
cp .env.example .env  # editar com suas keys
```

### Stack

| Camada | Ferramenta |
|---|---|
| Terminal | Ghostty (host, flatpak) |
| AI Inference (local) | Ollama (host, GPU NVIDIA) |
| AI (default) | Anthropic API + OpenAI API |
| Shell | zsh + starship + zoxide + fzf + atuin |
| Multiplexer | tmux |
| Editor | Neovim (init.lua próprio, sem distro) |
| AI no editor | codecompanion.nvim + avante.nvim |
| Pair-coding CLI | aider |
| Toolchain | mise |
| Container | Docker (Debian 12 slim) |
| Testes | bats (container/shell) + plenary.nvim |

Linguagens-alvo: Python, Go, JavaScript/TypeScript, Bash, Lua.

### Licença

- **Código** (Dockerfiles, scripts, configs em `code/`): [MIT](LICENSE)
- **Texto** (capítulos em `book/`, EPIC.md, este README): [CC BY-SA 4.0](LICENSE-content)

---

## 🇺🇸 About (short)

`watch-me-vim` is a state-of-the-art development environment built from scratch and documented as a book in chapters — written in Portuguese, with code and comments in English.

- **Ghostty** terminal on the host (GPU-accelerated).
- **Docker devcontainer** (Debian 12 slim) holding zsh, tmux, Neovim, LSPs, toolchains.
- **Hybrid AI**: Claude/ChatGPT as daily default; local Ollama (open-weight models on NVIDIA GPU) as offline/privacy fallback.
- **TDD for the environment itself** across 4 layers.
- **Build in public** — every technical decision becomes a chapter.

See [`EPIC.md`](EPIC.md) for the full plan (in Portuguese).

License: MIT for code, CC BY-SA 4.0 for content.
