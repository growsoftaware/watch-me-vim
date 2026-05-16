# EPIC — watch-me-vim

> Um ambiente de desenvolvimento estado-da-arte, **100% open-source**, com **IA local como coração**, construído **em pair-coding** e documentado **como um livro em capítulos** — em português.

| Campo | Valor |
|---|---|
| Documento | EPIC.md |
| Versão | 0.4 (noite autônoma executada — repo bootstrap + caps 1-5 + devcontainer + TDD scaffolding entregues) |
| Autor | André (ndr) |
| Pair / Coach | Claude Code (Opus 4.7) |
| Data | 2026-05-16 |
| Status | APROVADO pra M1 — 10 de 11 decisões fechadas; só D11 (secrets) pendente, não bloqueia |
| Idioma | Português (Brasil) |

---

## TL;DR (uma página)

Construir, do zero, um ambiente de desenvolvimento moderno onde:

- O terminal (**Ghostty**) roda no host com aceleração GPU.
- Tudo mais — shell (**zsh**), **tmux**, **Neovim**, toolchains, LSPs — vive num **devcontainer Docker** baseado em **Debian 12 slim**, reproduzível.
- A **IA é híbrida com switch transparente**: APIs comerciais (Claude, ChatGPT) como **default** pra pair-coding diário; **Ollama local** (modelos open-weight na RTX 4070 Ti) como **fallback offline / privacidade**. O ambiente funciona 100% sem assinatura — funciona *melhor* com ela.
- **Toda config tem teste** (TDD em 4 camadas: container, shell, nvim, workflow E2E).
- Cada decisão técnica vira **um capítulo** do livro/blog/série de vídeos. Documentação em PT-BR; código e comentários em EN.
- Repo no GitHub público desde commit 1, mas em modo **silent public** — divulgação só após M7.

Linguagens-alvo: **Python**, **Go** (backend), **JavaScript/TypeScript** (frontend), **Bash** e **Lua** (próprio ambiente).

---

## 1. O que estamos construindo

`watch-me-vim` é três coisas ao mesmo tempo:

1. **Um ambiente de dev real** — usado pelo André no dia-a-dia.
2. **Um livro/blog em capítulos** — cada decisão documentada em prosa publicável.
3. **Um repositório de referência** — outros devs clonam, leem, adaptam.

Os três coexistem no mesmo monorepo. Cada commit empurra os três simultaneamente: muda a config, atualiza o capítulo, atualiza o teste.

## 2. Manifesto — sete princípios

Estes são inegociáveis. Qualquer decisão que conflite com um deles precisa ser justificada explicitamente no documento.

1. **Opensource-first, comercial-aware.** Toda escolha começa avaliando alternativas open. APIs comerciais (Anthropic, OpenAI) entram como ferramentas adicionais, **não como substitutas obrigatórias**. Modelos open-weight via Ollama precisam estar configurados e funcionais sempre.
2. **Sem dependência obrigatória de assinatura.** O ambiente é **completamente usável offline e sem nenhuma API key configurada**. Edição, LSP, completion, navegação, testes, debugger — tudo funciona sem IA externa. APIs comerciais amplificam o ambiente; não o tornam viável.
3. **IA é o coração, não o adorno.** Pair-coding é tão central quanto o editor. **Default: APIs comerciais** (Claude / ChatGPT) pra interação diária. **Fallback: Ollama local** (offline, privacidade absoluta, custo zero). Switch deve ser transparente — uma keymap, uma flag.
4. **TDD pro próprio ambiente.** Toda mudança em config tem teste. O ambiente é software, e software sem teste é dívida.
5. **Reproduzibilidade total.** `git clone` + um comando = ambiente idêntico em qualquer máquina x86_64 com Docker. GPU NVIDIA é desejável (acelera Ollama) mas não obrigatória — sem GPU, modelos locais ficam mais lentos, APIs comerciais continuam intactas.
6. **Documentação é cidadã de primeira.** A cada decisão técnica corresponde um capítulo. Não escrever o capítulo equivale a não merge.
7. **Pair-coding como modo padrão.** Tanto durante a construção quanto no produto final. O fluxo solo é exceção, não regra.

## 3. Público-alvo

**Leitor primário:** dev brasileiro intermediário-avançado, com 3+ anos de carreira, que:
- Já mexeu com vim/nvim mas se sente meio amador na config.
- Cansou de pagar Cursor/Copilot ou quer fugir da dependência.
- Tem hardware razoável (GPU ≥ 8 GB VRAM) ou tá disposto a usar modelos menores.
- Lê português e prefere conteúdo em português, mas é fluente em inglês técnico.

**Leitor secundário:** dev iniciante curioso, que ainda não dominou nem o terminal direito — pra ele o livro vira um *long arc* de aprendizado, lê em 6 meses.

**Espectador (vídeos):** público mais amplo, gosta de live coding sem corte, valoriza ver o processo real (incluindo os erros).

## 4. O que watch-me-vim NÃO é

- **Não é um tutorial pra iniciante absoluto.** Espera-se familiaridade com linha de comando, git, e conceitos básicos de Docker.
- **Não é uma cruzada contra IDEs pagas.** É uma alternativa documentada, não um manifesto político.
- **Não é "minha config dotfiles, clona aí".** Cada decisão tem capítulo. Sem capítulo, sem commit.
- **Não é otimizado pra produtividade imediata.** Quem quer "rápido" pega LazyVim. Quem quer entender, fica aqui.

## 5. Arquitetura geral

```
┌─────────────────────────────────────────────────────────────┐
│ HOST  (Pop!_OS 22.04, X11, Intel + NVIDIA 4070 Ti 12GB)     │
│                                                             │
│   ┌──────────────┐         ┌────────────────────────────┐   │
│   │   Ghostty    │         │   Ollama                   │   │
│   │  (terminal,  │         │   (LLM server, GPU)        │   │
│   │   GPU-accel) │         │   ┌──────────────────────┐ │   │
│   └──────┬───────┘         │   │ Qwen2.5-Coder-XB     │ │   │
│          │                 │   │ ou DeepSeek-Coder    │ │   │
│          │                 │   └──────────────────────┘ │   │
│          │                 └──────────┬─────────────────┘   │
│          │ docker exec               localhost:11434         │
│          ▼                           ▲                       │
│   ┌────────────────────────────────┐ │                       │
│   │  CONTAINER (devcontainer)      │ │                       │
│   │  ────────────────────────────  │ │                       │
│   │  zsh + starship                │ │                       │
│   │  tmux                          │ │                       │
│   │  ┌──────────────────────────┐  │ │                       │
│   │  │ Neovim                   ├──┘ via HTTP                │
│   │  │  - LSPs (Py/Go/JS/...)   │                            │
│   │  │  - codecompanion.nvim    │                            │
│   │  │  - testes plenary        │                            │
│   │  └──────────────────────────┘                            │
│   │  aider (CLI pair-coding)                                 │
│   │  toolchains: mise (py/go/node/...)                       │
│   │  mounts: ~/dev (rw), ~/.gitconfig (ro), ~/.ssh (ro)      │
│   └──────────────────────────────────────────────────────────┘
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

**Princípio de separação:** Host = coisas que precisam de GPU/integração nativa (terminal, inferência). Container = coisas que precisam de isolamento e reprodução (toolchains, editor, configs).

## 6. Camadas e responsabilidades

| Camada | Responsabilidade | Onde mora |
|---|---|---|
| Display | Render GPU-acelerado de texto | Host (Ghostty) |
| AI Inference | Rodar LLMs locais | Host (Ollama) |
| Shell | REPL, history, prompt, completion | Container (zsh) |
| Multiplexer | Sessões persistentes, splits | Container (tmux) |
| Editor | Edição, LSP, completion, formatação | Container (nvim) |
| AI Client | Conectar editor ↔ Ollama | Container (codecompanion.nvim) |
| Pair-Coding CLI | Conversa multi-turn com contexto de repo | Container (aider) |
| Toolchain | Versões de runtimes (py/go/node) | Container (mise) |
| Testing | Validar configs em CI | Container + GitHub Actions |

## 7. Linguagens-alvo e LSPs

| Linguagem | Uso | LSP | Linter | Formatter | Debugger |
|---|---|---|---|---|---|
| Python | Backend, ML, IA | basedpyright | ruff | ruff format | debugpy |
| Go | Backend, infra | gopls | (built-in) | gofumpt | delve |
| JavaScript/TS | Frontend | vtsls (ou tsserver) | biome ou eslint | prettier ou biome | js-debug |
| Bash | Scripts do ambiente | bash-language-server | shellcheck | shfmt | bashdb |
| Lua | Config do próprio nvim | lua-language-server | selene | stylua | — |
| Dockerfile | Container | dockerls | hadolint | — | — |
| Markdown | Docs do projeto | marksman | markdownlint-cli2 | prettier | — |

**Rust, Elixir, Zig** entram em capítulos extras opcionais (não compõem a v1).

## 8. Stack de IA — o coração do projeto

### 8.1 Três papéis distintos de IA neste projeto

| Papel | Quem | Quando | Custo |
|---|---|---|---|
| **Bootstrap** | Claude Code (Opus 4.7) | Construindo o watch-me-vim com o André | Anthropic API |
| **Default (Daily Cloud)** | Claude (Sonnet/Opus) + ChatGPT (GPT-4/5) | Pair-coding diário no ambiente pronto | Anthropic + OpenAI API |
| **Fallback (Daily Local)** | Ollama + modelos open-weight | Offline, privacidade absoluta, custo zero | Eletricidade + GPU |

**Regra arquitetural**: o ambiente DEVE funcionar em qualquer um dos modos. Tirar API keys = cai pra local. Tirar GPU = cai pra cloud. Tirar ambos = ambiente continua editável (sem IA, só LSP/completion clássico).

### 8.2 APIs comerciais — gerência

- **Providers**: Anthropic (Claude), OpenAI (ChatGPT). Sem GitHub Copilot (overlap com Claude).
- **Credenciais**: `ANTHROPIC_API_KEY`, `OPENAI_API_KEY` em arquivo `.env` no host, **nunca commitado**, montado read-only no container.
- **Secrets management**: a definir em capítulo dedicado (D11, nova decisão pendente — ver §15). Opções: arquivo `.env` simples, `sops` com chave GPG, `pass`, `1Password CLI`.
- **Quota/custo**: cada capítulo do livro reporta custo aproximado da sessão IA. Transparência sobre o tarifário.

### 8.3 Servidor local de inferência

- **Ollama** (escolhido): API simples (`localhost:11434`), GPU NVIDIA out-of-the-box, gerência de modelos por CLI.
- Roda **no host**, não no container (acesso direto à GPU sem `nvidia-container-toolkit`).
- Container acessa via `host.docker.internal:11434` (ou `--network host` em dev).

### 8.4 Modelos locais candidatos (4070 Ti = 12 GB VRAM)

| Modelo | Tamanho | Quantização | VRAM | Velocidade | Qualidade código |
|---|---|---|---|---|---|
| **Qwen2.5-Coder-7B** | 7B | Q6_K | ~6 GB | rápido | boa |
| **Qwen2.5-Coder-14B** | 14B | Q5_K_M | ~10 GB | médio | muito boa |
| **Qwen2.5-Coder-32B** | 32B | Q4_K_M | ~19 GB | lento (offload CPU) | excelente |
| **DeepSeek-Coder-V2-Lite** | 16B (MoE, 2.4B ativos) | Q5_K_M | ~10 GB | muito rápido | muito boa |
| **Codestral-22B** | 22B | Q4_K_M | ~12 GB no limite | médio | muito boa |

Recomendação inicial pro fallback: **DeepSeek-Coder-V2-Lite** (responsividade) + **Qwen2.5-Coder-14B** como segunda opção (qualidade). Detalhes técnicos no Cap. 23.

### 8.5 Integração com Neovim

Plugin primário: **codecompanion.nvim**. Razão decisiva: suporta nativamente Anthropic, OpenAI e Ollama via mesmo adapter pattern. O switch entre default cloud e fallback local fica em **uma única keymap** (`<leader>am` — *AI Model*).

Capacidades cobertas:
- Chat dock dentro do nvim com contexto do buffer
- Inline edits (texto selecionado → comando → diff)
- Slash commands customizados (`/explain`, `/test`, `/fix`)

### 8.6 CLI de pair-coding

- **aider** — escreve patches direto no repo via git, multi-turn, suporta Anthropic, OpenAI e Ollama. Mesma lógica de switch.
- Configuração: `~/.aider.conf.yml` define modelo default + atalhos pra alternar.

### 8.7 Roteamento default → fallback

Heurísticas implementáveis (Cap. 26):
- **Manual**: keymap `<leader>am` abre menu com 3 modelos (Claude / GPT / Ollama).
- **Automático por contexto**:
  - Buffer com conteúdo de segredo (`.env`, `secrets/`) → força local.
  - Sem internet → força local.
  - API rate-limited → cai pra local automaticamente.
- **Por tipo de task**:
  - Completion inline → sempre local (latência).
  - Chat multi-turn → default cloud.
  - Geração de testes → default cloud.

### 8.8 Capacidades alvo (v1)

- [ ] Chat dentro do nvim com contexto do buffer atual (default cloud)
- [ ] Inline completion (sempre local, latência crítica)
- [ ] Switch transparente entre modelos via keymap
- [ ] Code review automático no pre-commit hook
- [ ] Geração de testes a partir de função selecionada
- [ ] Explicação de erro de runtime (cola stack trace, pergunta)
- [ ] Detecção automática de "estou em arquivo sensível" → força local
- [ ] Dashboard simples de custo: linha no statusline com tokens gastos na sessão

## 9. TDD: testando o próprio ambiente

Quatro camadas, cada uma com sua ferramenta.

### 9.1 Camada Container

Ferramenta: **bats** + Docker healthchecks.

Exemplos de teste:
- "A imagem builda em menos de 60s com cache quente."
- "Após `docker compose up`, `which nvim` retorna caminho válido."
- "GPU é acessível dentro do container (`nvidia-smi` funciona)."
- "Mount `~/dev` está em `/home/dev/dev` com permissão de escrita."

### 9.2 Camada Shell

Ferramenta: **bats** (ou shellspec).

Exemplos:
- "Após source do .zshrc, alias `g` existe e expande pra `git`."
- "Função `mkcd` cria diretório e entra nele."
- "Prompt mostra branch git em repo git."

### 9.3 Camada Neovim

Ferramenta: **plenary.nvim** (estilo busted: `describe`/`it`).

Exemplos:
- "Após startup, plugin `nvim-cmp` está carregado."
- "Em buffer `.py`, atalho `<leader>gd` chama `vim.lsp.buf.definition`."
- "Telescope abre em <100ms num repo de 10k arquivos."
- "Codecompanion responde a `:CodeCompanion` com Ollama configurado."

### 9.4 Camada Workflow (E2E)

Ferramenta: **tmux** scripting (`send-keys` + `capture-pane`) ou **expect**.

Exemplos:
- "Abrindo Ghostty → docker exec → tmux new → nvim, tempo total < 2s."
- "Em sessão tmux pré-criada, `<prefix> e` abre fzf-edit."

### 9.5 CI

GitHub Actions roda as 4 camadas em push. Camada 1-3 sempre; camada 4 só em PR pra `main`. Custos: zero (runner gratuito do GH cobre).

## 10. Linguagem do conteúdo

### 10.1 Regra geral
- **Documentação, capítulos do livro, mensagens de erro custom, READMEs** → **PT-BR**.
- **Código, comentários inline, nomes de variáveis/funções, mensagens de commit** → **EN**.

### 10.2 Por quê
- Código em inglês = portátil mundialmente, qualquer dev que abrir o repo entende.
- Docs em português = identidade, atende público brasileiro, diferencial editorial (pouco conteúdo desse nível em PT-BR).

### 10.3 Termos técnicos: regras de tradução
- Mantém em inglês quando jargão consolidado: *plugin*, *linter*, *shell*, *commit*, *buffer*, *prompt*, *snippet*, *daemon*.
- Traduz quando há equivalente cristalino: performance → desempenho (opcional), file → arquivo, folder → pasta.
- Mistura aceita: "fazer um commit", "rodar o linter", "configurar o LSP".

### 10.4 Estilo editorial
- **Voz: 1ª pessoa do plural** ("vamos", "testamos", "decidimos") — narrativa de jornada compartilhada.
- **Tom**: confessional + técnico. Mostra erros, becos sem saída, mudanças de ideia.
- **Tamanho de parágrafo**: curto. Sem walls of text.
- **Cada capítulo abre com**: motivação (por quê isso agora?), decisão da sessão, e um TL;DR de 3 linhas.
- **Cada capítulo fecha com**: o que ficou pendente, próximo capítulo, e (opcional) um exercício pro leitor.

### 10.5 Revisão linguística
- André escreve o draft do capítulo.
- Claude revisa: gramática, fluxo, redundância, sugestões de reescrita.
- André aceita/rejeita revisões. Voz autoral é dele.

## 11. Estrutura do livro / blog

### Parte I — Fundações
1. Manifesto — por que existir
2. Arquitetura — host vs container, e por quê
3. Pop!_OS e a sessão X11 — o terreno onde construímos
4. Terminal (Ghostty) — instalação, config, primeiro contato
5. Shell (zsh ou fish, ver §15) — prompt, history, completions

### Parte II — Container de desenvolvimento
6. Docker e devcontainer — Dockerfile do zero
7. Mounts, usuário não-root, secrets
8. GPU passthrough — NVIDIA Container Toolkit
9. Multiplexer (tmux) — sessões, splits, copy-mode
10. Toolchain manager (mise) — Python, Go, Node

### Parte III — IDE em primeiro tempo
11. Neovim — `init.lua` do zero, sem distro
12. Plugin manager (lazy.nvim)
13. LSP — arquitetura, mason, nvim-lspconfig
14. Completion (nvim-cmp + sources)
15. Treesitter — parsing, highlighting, text objects
16. Fuzzy finding (fzf-lua ou telescope)
17. File tree (oil.nvim ou nvim-tree)
18. Git integration (gitsigns + neogit + diffview)
19. Snippets (LuaSnip + friendly-snippets)
20. Debugging (nvim-dap)
21. Testes (neotest)

### Parte IV — IA nativa e open-source
22. Ollama no host — instalação, GPU
23. Modelos — quantização, escolha, benchmark
24. codecompanion.nvim — chat dentro do editor
25. aider — pair-coding no CLI
26. Inline completion (se viável com latência local)
27. Code review automatizado via pre-commit
28. Avaliação contínua — eval de qualidade dos modelos

### Parte V — Linguagens específicas
29. Python — pyright, ruff, debugger, venv
30. Go — gopls, delve, gotests
31. JavaScript/TypeScript — vtsls, biome, vitest
32. Bash & Lua — scripts e config do próprio ambiente

### Parte VI — TDD do ambiente
33. Por que testar config
34. plenary.nvim — testando o nvim
35. bats — testando shell e container
36. Workflows E2E com tmux scripting
37. CI no GitHub Actions

### Parte VII — Polimento e publicação
38. Performance — cold start, perfil, otimização
39. Migração — clonando o ambiente em outra máquina
40. Publicação — hospedando o livro/blog
41. Visão de longo prazo — próximos 12 meses

> 41 capítulos é o esqueleto, não promessa. Vai mexer, fundir, expandir conforme andar.

## 12. Estrutura de diretórios do projeto

```
watch-me-vim/
├── EPIC.md                      # este documento (vivo)
├── README.md                    # entry point bilíngue
├── CHANGELOG.md                 # mudanças do projeto
├── LICENSE                      # licença do código (MIT?)
├── LICENSE-content              # licença do texto (CC-BY-SA?)
│
├── book/                        # o livro/blog
│   └── pt-BR/
│       ├── 00-prefacio.md
│       ├── 01-manifesto.md
│       ├── 02-arquitetura.md
│       ├── ...
│       └── 41-visao-longo-prazo.md
│
├── code/                        # configs reais do ambiente
│   ├── ghostty/                 # ~/.config/ghostty
│   ├── shell/                   # zsh ou fish
│   ├── tmux/                    # ~/.tmux.conf
│   ├── nvim/                    # ~/.config/nvim
│   ├── mise/                    # toolchain
│   └── docker/                  # Dockerfile, compose, scripts
│
├── tests/                       # TDD do ambiente
│   ├── container/               # bats + docker healthchecks
│   ├── shell/                   # bats
│   ├── nvim/                    # plenary specs
│   └── e2e/                     # tmux scripting
│
├── ai/                          # configs e prompts de IA
│   ├── ollama/
│   │   ├── models.md            # modelos instalados, comandos
│   │   └── Modelfile.*          # custom Modelfiles
│   ├── prompts/                 # system prompts versionados
│   └── eval/                    # benchmarks dos modelos
│
├── scripts/                     # helpers (install, dev, test)
│   ├── install.sh
│   ├── dev                      # wrapper: docker exec + tmux
│   └── test                     # roda as 4 camadas
│
├── .github/
│   └── workflows/
│       ├── test-container.yml
│       ├── test-shell.yml
│       └── test-nvim.yml
│
└── .editorconfig
```

## 13. Métricas de sucesso

Tudo que importa precisa ser mensurável. Estas são as métricas-norte:

| Métrica | Alvo v1 | Como medir |
|---|---|---|
| Cold start: Ghostty → nvim pronto | < 2 s | tmux scripting + `date +%s%N` |
| Startup do nvim (sem arquivo) | < 100 ms | `nvim --startuptime` |
| Setup numa máquina nova (clone → ambiente rodando) | < 15 min | cronômetro humano |
| Latência de chat IA (1ª token) | < 1 s | log do codecompanion |
| Cobertura de testes (configs com teste / configs totais) | > 70% | script de contagem |
| CI verde em main | sempre | GH Actions |
| Capítulos escritos / decisões tomadas | 1:1 | manualmente |

## 14. Roadmap em milestones

**M1 — Fundação (semana 1-2)**
- EPIC validado, decisões §15 fechadas
- Estrutura de diretórios criada, repo no GitHub
- Capítulos 1-2 escritos (Manifesto, Arquitetura)
- Ghostty instalado e funcional no host

**M2 — Container vivo (semana 3-4)**
- Dockerfile + compose funcionais
- GPU passthrough validado (`nvidia-smi` dentro)
- Wrapper `dev` que abre tmux dentro do container
- Capítulos 6-10 escritos
- Primeira camada de testes (container) verde no CI

**M3 — Editor mínimo (semana 5-7)**
- Nvim com init.lua próprio, sem distro
- LSP funcionando pra pelo menos Python e Go
- Completion, treesitter, fuzzy, file tree
- Capítulos 11-17 escritos
- Testes nvim verdes

**M4 — Coração IA (semana 8-10)**
- Ollama rodando no host com modelo escolhido
- codecompanion conversando com Ollama
- aider funcionando
- Eval inicial de qualidade
- Capítulos 22-25 escritos

**M5 — Linguagens completas (semana 11-13)**
- Python, Go, JS/TS com debug + teste integrados
- Capítulos 29-31 escritos

**M6 — TDD completo (semana 14-15)**
- 4 camadas de teste no CI
- > 70% de cobertura de configs
- Capítulos 33-37 escritos

**M7 — Lançamento público (semana 16)**
- Repo público no GitHub
- Blog hospedado e indexado
- Anúncio inicial (LinkedIn, Twitter, Reddit/r/neovim, etc)

Total previsto: ~4 meses. Realista? A definir após M1.

## 15. Decisões — fechadas e pendentes

### Fechadas

| Cód. | Decisão | Escolha | Versão |
|---|---|---|---|
| **D1** | Shell | **zsh** + starship + zoxide + fzf + atuin | v0.2 |
| **D2** | Distro container | **Debian 12 slim** | v0.2 |
| **D3** | Toolchain manager | **mise** (sucessor moderno do asdf, escrito em Rust) | v0.3 |
| **D4** | Modelo IA — papel default vs fallback | **Híbrido**: APIs comerciais (Claude + ChatGPT) como default; Ollama com DeepSeek-Coder-V2-Lite + Qwen2.5-Coder-14B como fallback | v0.2 |
| **D5** | Plugin IA primário no nvim | **Ambos** — codecompanion.nvim primeiro (chat dock, suporte aos 3 backends); avante.nvim depois (inline edit Cursor-like). Capítulo comparativo cobre quando usar cada. | v0.3 |
| **D6** | Fuzzy finder | **fzf-lua** | v0.3 |
| **D7** | File tree / explorer | **oil.nvim** (edita diretório como buffer) | v0.3 |
| **D8** | Hospedagem do blog | **GitHub Pages** (por enquanto) — migrar pra Cloudflare Pages + domínio próprio na M7 se fizer sentido | v0.3 |
| **D9** | Licenças | **MIT** pro código + **CC-BY-SA-4.0** pro texto (decisão v1 — pode flexibilizar pra CC-BY-4.0 antes do go-public) | v0.3 |
| **D10** | Visibilidade do repo | **Silent public** — público no GitHub desde commit 1, sem divulgação até M7 | v0.2 |

### Pendentes

#### D11 — Secrets management
- **Opções**: (a) `.env` simples no host, montado read-only no container; (b) `sops` com chave GPG/age; (c) `pass` (password-store); (d) `1Password CLI` (não-opensource, descartado pelo manifesto §2).
- **Recomendação**: (a) pra v1 (simplicidade), migrar pra (b) `sops` no M6 com capítulo dedicado.
- **Impacto**: baixo (refatoração isolada).
- **Status**: não bloqueia M1. Fechamos quando chegar no capítulo do container ou da IA cloud, o que vier primeiro.

## 16. Convenções

### 16.1 Commits — Conventional Commits + escopo
Formato: `<type>(<scope>): <subject>`

Tipos: `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `ci`, `perf`.

Escopos: `ghostty`, `tmux`, `nvim`, `ai`, `docker`, `book`, `tests`, `ci`.

Exemplos:
```
feat(nvim): add codecompanion with Ollama backend
docs(book): write chapter 11 (nvim init.lua from scratch)
test(container): add bats spec for nvidia-smi availability
```

### 16.2 Branches
- `main` — sempre verde, deployável.
- `feat/<scope>-<short-desc>` — uma feature por branch.
- `book/<chapter-number>-<slug>` — pra capítulos.
- PRs mesmo solo. Self-review explícito antes de merge.

### 16.3 Naming
- Arquivos: `kebab-case.md`, `snake_case.lua`, `kebab-case.sh`.
- Funções Lua: `snake_case`.
- Variáveis env: `WMV_*` prefixo (`WMV_AI_MODEL`, `WMV_CONTAINER_NAME`).

### 16.4 Versionamento
- SemVer no repo. v0.x até M7.
- `EPIC.md` tem versionamento próprio em §0 (v0.1, v0.2...).

## 17. Distribuição

### 17.1 Repositório
- GitHub, sob org pessoal do André (a decidir: `ndrtmaciel`, `andre-tmaciel`, ou cria org `watch-me-vim`).
- Issues abertos. Discussions habilitado.

### 17.2 Blog
- **GitHub Pages** com static site generator (Astro recomendado) — D8 fechada.
- URL inicial: `https://<github-user>.github.io/watch-me-vim` (silent public).
- Migração futura (M7): domínio próprio + Cloudflare Pages se houver demanda.

### 17.3 Vídeos
- YouTube canal a criar.
- Live coding sem corte; depois recorta highlights de 5-10 min.
- Cada capítulo do livro vira 1 vídeo. Capítulos densos podem virar série.

### 17.4 Newsletter
- (opcional, fase M7+) — Buttondown ou listmonk self-hosted.

## 18. Próximos 5 passos concretos

Ordem para a próxima sessão de trabalho.

1. **Validar este EPIC** — André lê, comenta, decide as 10 questões da §15.
2. **Reorganizar tasks** baseado nas decisões.
3. **`git init` em `~/dev/watch-me-vim`** + criar `README.md` bilíngue + `LICENSE` + estrutura de diretórios da §12 (sem conteúdo nos arquivos ainda).
4. **Escrever o Capítulo 1 — Manifesto** em `book/pt-BR/01-manifesto.md` (André draft, Claude revisa).
5. **Criar repo público no GitHub** e fazer primeiro push. Build in public começa aqui.

## 19. Histórico do documento

| Versão | Data | Autor | Mudanças |
|---|---|---|---|
| 0.1 | 2026-05-16 | Claude (com André) | Draft inicial — manifesto, arquitetura, 41 capítulos, 10 decisões pendentes. |
| 0.2 | 2026-05-16 | Claude (com André) | Fechadas D1 (zsh+starship+zoxide+fzf+atuin), D2 (Debian 12 slim), D4 (IA híbrida: cloud default + Ollama fallback), D10 (silent public). Manifesto reescrito (P1, P2, P3, P5): saiu de "100% opensource zero assinatura" para "opensource-first com APIs comerciais como amplificador opcional, ambiente funcional sem nenhuma assinatura". §8 reescrita completamente em torno do modelo de 3 papéis (Bootstrap/Default/Fallback). Adicionada D11 (secrets management). Anti-decisão registrada no Apêndice C. |
| 0.3 | 2026-05-16 | Claude (com André) | Fechadas D3 (mise), D5 (codecompanion + avante), D6 (fzf-lua), D7 (oil.nvim), D8 (GitHub Pages por enquanto), D9 (MIT + CC-BY-SA-4.0). Restou apenas D11 pendente. EPIC aprovado para início de M1. Próximo passo: noite autônoma de implementação com multi-agents. |
| 0.4 | 2026-05-17 | Claude (autônomo, com 5 agents em paralelo) | Noite autônoma executada. Entregue: bootstrap completo do repo (44 arquivos), capítulos 1-5 do livro (~7.200 palavras), devcontainer Debian 12 slim (imagem 713MB buildada e validada), TDD scaffolding com 14 testes verdes. Ghostty não instalou (Flathub vazio para o app-id esperado — documentado, sem tentativa de fix). Decisões autônomas registradas em SESSION-LOG.md, próximos passos em MORNING-TODO.md. |

---

## Apêndice A — Glossário de termos técnicos

(Stub. A preencher conforme termos forem aparecendo nos capítulos. Cada termo tem: definição em PT, equivalente EN, contexto onde aparece.)

## Apêndice B — Referências e inspirações

(Stub. Vai listar: dotfiles de referência consultados, livros que inspiraram o formato, blogs/canais que servem de norte editorial.)

## Apêndice C — Coisas que decidimos NÃO fazer (e por quê)

### C.1 Não vamos com "100% opensource sem APIs comerciais" (anti-decisão da v0.1)

**Considerado em v0.1.** A premissa original era "100% open-source, fugir de assinaturas". Em v0.2 foi reposicionada para híbrido.

**Razão da mudança**: as melhores ferramentas de IA pra pair-coding em 2026 (Claude Sonnet/Opus, GPT-4/5) ainda têm vantagem significativa em raciocínio multi-step e qualidade de código sobre modelos open-weight rodáveis em hardware de consumidor (4070 Ti). Forçar uso exclusivo de modelos locais resultaria em ambiente subutilizado no dia-a-dia.

**O que preservamos**: o ambiente continua **funcional sem nenhuma assinatura** (princípio P2 do manifesto). APIs comerciais amplificam, não viabilizam. Modelos open-weight via Ollama são parte obrigatória da instalação, não opcional.

**Custo editorial**: o projeto saiu da categoria "fuja-de-assinaturas" (rara, diferenciada) e entrou na categoria "ambiente híbrido com switch transparente" (mais povoada, mas ainda pouco coberta em PT-BR com TDD + livro estruturado).

### C.2 Não vamos com GitHub Copilot
Overlap funcional com Claude/codecompanion + assinatura adicional. Sem ganho marginal.

### C.3 Não vamos com Alpine no container
musl libc quebra pacotes Python comuns (NumPy, Pandas, ML). Glibc do Debian elimina classe inteira de bugs.

### C.4 Não vamos com LazyVim ou NvChad
Tese editorial é "construir do zero, entender cada decisão". Distros pré-prontas resolvem o problema oposto.

### C.5 Não vamos com tmuxinator
Tem alternativas mais simples e idiomáticas em script bash/zsh ou plugins como `tmux-sessionx`. Reavaliar em capítulo dedicado.

### C.6 Não vamos com vim (8.x), só Neovim
Ecossistema de plugins modernos é predominantemente Lua/Neovim. Manter vim seria duplicar trabalho sem ganho.

### C.7 Não vamos com flatpak pro Ghostty (apesar de ter sido a 1ª escolha)

**Considerado em v0.3.** A intuição era `flatpak --user` (não-destrutivo, sem sudo, isolado). O Agent C tentou na noite autônoma e falhou: o app-id `com.mitchellh.ghostty` (e 6 variantes testadas) **não está publicado no Flathub** em 2026-05.

**Substituído por**: `snap install ghostty --classic`, publisher Canonical (Ken VanDine, verified), license MIT idêntica ao upstream, contact apontando pro repositório oficial. Documentado em `code/ghostty/INSTALL-LOG.md` (histórico cronológico das duas tentativas).

**Por que não build-from-source com Zig**: alto custo de manutenção; o snap é, na prática, build-from-source automatizado por terceiro confiável. Fica como capítulo opcional.

**Reabrir essa decisão se**: o pacote aparecer no Flathub e a gente quiser confinamento mais estrito; ou se o snap mudar de mantenedor pra alguém menos confiável.
