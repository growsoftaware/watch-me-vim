---
title: "Ghostty — o terminal GPU-acelerado que vira porta de entrada"
chapter: 4
part: "Fundações"
date: 2026-05-16
status: draft
summary: >
  Por que escolhemos Ghostty entre os terminais GPU-acelerados de 2026,
  como instalar via flatpak --user de forma não-destrutiva, primeira
  config minimalista, e o que significa "shell integration" — a parte
  que mais melhora a vida no terminal sem ninguém perceber.
tags: [ghostty, terminal, flatpak, shell-integration, fundacoes]
---

## TL;DR

- Ghostty é o terminal nativo, GPU-acelerado, escrito em Zig por Mitchell Hashimoto.
- Instalamos via `flatpak --user`, sem sudo, isolado, atualizável.
- Config inicial tem fonte, padding, opacidade sutil, *shell integration* pra zsh.

---

## O que é Ghostty

Ghostty é um emulador de terminal que apareceu em beta em 2024, ganhou release pública em 2024-12, e em 2026 já é um dos terminais GPU-acelerados mais comentados em comunidades Linux. Características que importam pra esta decisão:

- **Nativo**: binário compilado, não Electron. Latência de teclado baixa.
- **GPU-acelerado**: rasteriza glifos via Metal (macOS) ou OpenGL (Linux). Em monitores de alta resolução / alta taxa de atualização, isso é a diferença entre "responsivo" e "leve".
- **Escrito em Zig**: detalhe técnico interessante, sem implicação prática pro usuário final além de "binário pequeno, sem runtime".
- **Mantenedor primário**: Mitchell Hashimoto (cofundador da HashiCorp). Sinaliza projeto com fôlego.

## Por que Ghostty (e não Alacritty, Kitty, WezTerm, Foot)

Não existe terminal "melhor" em abstrato — existe o que casa com o ambiente. Comparativo curto entre os candidatos sérios em 2026:

**Alacritty.** Talvez o mais antigo dos modernos GPU-acelerados. Rápido, simples, config em YAML. Mas: não suporta ligaduras de fonte, não tem tabs nem splits (a filosofia é "use tmux"), e sem shell integration nativa. A gente vai usar tmux mesmo, então a falta de splits não dói — mas a falta de ligaduras e shell integration sim.

**Kitty.** Muito rápido, super features (imagens inline, hyperlinks, kitty-shell-integration), config em sintaxe própria, scripting via Python. Opinionated demais em alguns lugares (próprio protocolo de imagem, próprio protocolo de teclado) — coisas que funcionam só dentro do Kitty. Pra um livro que valoriza componentes desacoplados, é fricção.

**WezTerm.** Config em Lua, multiplexing built-in, suporte SSH primeiro-classe. Excelente — mas o multiplexing dele se sobrepõe ao tmux que a gente vai usar de qualquer jeito (Cap. 9). Ter duas camadas de multiplexer é confusão garantida.

**Foot.** Lindo e mínimo, mas **só Wayland**. Como o Cap. 3 fechou em X11, isso elimina Foot da disputa.

**Ghostty.** Default sensato em tudo (faz a maioria das coisas certas sem config), shell integration nativa via OSC, mantenedor sério, comunidade ativa. Junto com Alacritty é o que mais respeita o "small, sharp tool" — e ganha de Alacritty na shell integration e nas ligaduras.

Conclusão: **Ghostty** pro watch-me-vim.

## Por que `flatpak --user` (e não build-from-source com Zig)

A página oficial do Ghostty oferece duas rotas em Linux: pacote pré-compilado (Flatpak / AppImage / pacotes de distro) ou build-from-source com Zig. A gente vai com flatpak `--user` por três motivos:

1. **Simplicidade**. `flatpak install --user --assumeyes flathub com.mitchellh.ghostty` instala e acabou. Build-from-source exige instalar Zig na versão exata, dependências de sistema, configurar prefixo. Faz sentido num capítulo sobre Zig — não num capítulo cuja tese é "agora a gente tem terminal".
2. **Atualização automática**. `flatpak update --user` mantém a versão fresca. Em build-from-source, atualizar é re-clonar, re-compilar, re-instalar.
3. **Não-destrutivo**. `--user` escreve sob `~/.local/share/flatpak`, não toca em `/usr`, não pede `sudo`. Se a gente quiser remover, é uma linha. Se quiser testar uma versão Beta em paralelo, também é uma linha.

O preço: o app roda em sandbox flatpak, com restrições de filesystem que vão precisar de ajuste pontual (`flatpak override --user` em alguns casos). Vale a pena pelo isolamento — e a gente cobre os overrides quando aparecem.

## Passo-a-passo de instalação

O repo tem o script pronto em `scripts/install-ghostty.sh`. Ele faz exatamente quatro coisas:

1. Verifica se `flatpak` existe na máquina.
2. Garante que o remote `flathub` está adicionado no escopo `--user` (esta máquina já tinha o remote no `--system`; adicionar no `--user` evita ambiguidade na hora do install).
3. Instala (ou atualiza, se já existir) `com.mitchellh.ghostty` em `--user`.
4. Roda um *smoke-test* tentando algumas variações de flag (`--version`, `+version`, `--help`) — Ghostty mudou a superfície de CLI ao longo das versões, então a gente aceita qualquer uma que retorne 0.

Executando:

```bash
$ bash scripts/install-ghostty.sh
[install-ghostty] flatpak found: Flatpak 1.14.6
[install-ghostty] Ensuring flathub remote exists at --user scope...
[install-ghostty] Installing com.mitchellh.ghostty from flathub (--user)...
...
```

> **Nota da primeira execução real:** na primeira tentativa, em 2026-05-16, o app `com.mitchellh.ghostty` não estava disponível no Flathub (`error: Nothing matches com.mitchellh.ghostty in remote flathub`). O log completo está em `code/ghostty/INSTALL-LOG.md`. Esse é o tipo de fricção que o livro **não esconde**: o terminal de referência que a gente quer usar não estava onde a documentação dizia que estaria. As opções nesse caso são esperar publicação oficial, usar tarball do GitHub releases, ou compilar do source. Esse desvio vira capítulo separado quando o André escolher a rota.

Quando o install funciona, dá pra rodar o terminal com:

```bash
flatpak run com.mitchellh.ghostty
```

E sugerimos um alias pro `.zshrc` (que a gente vai escrever no próximo capítulo) pra encurtar:

```zsh
alias ghostty="flatpak run com.mitchellh.ghostty"
```

## Primeira config

Ghostty procura config em `$XDG_CONFIG_HOME/ghostty/config` quando rodado de forma nativa. Sob `flatpak --user`, o caminho efetivo é:

```
~/.var/app/com.mitchellh.ghostty/config/ghostty/config
```

A config que entra no repo está em `code/ghostty/config`. Versão resumida:

```ini
# font-family = JetBrainsMono Nerd Font    # opcional — ver capítulo de fontes
font-size = 14

window-padding-x = 12
window-padding-y = 12

background-opacity = 0.95

# theme = catppuccin-mocha

shell-integration = zsh
shell-integration-features = cursor,sudo,title

copy-on-select = true
mouse-hide-while-typing = true

keybind = ctrl+shift+k=clear_screen
keybind = ctrl+shift+r=reset
```

Decisões deliberadas:

- **Fonte comentada por padrão.** Não dá pra assumir que toda máquina tem JetBrainsMono Nerd Font instalada. Com a linha comentada, Ghostty escolhe a melhor monospaced do sistema e a gente cobre instalação de fontes em capítulo dedicado mais à frente.
- **Tamanho 14.** Compromisso entre densidade e cansaço visual em 1080p/1440p. Vai mudar quando virar setup de monitor 4K.
- **Padding 12 px em ambos os eixos.** Texto colado na borda da janela é desconfortável. 12 px é sutil — mais que isso começa a desperdiçar área útil.
- **Opacidade 0.95.** A gente prometeu "subtle". Vidro fosco discreto pra dar sensação de profundidade sem competir com o conteúdo.
- **Tema comentado.** O André escolhe. Sugestões: `catppuccin-mocha`, `dracula`, `GruvboxDark`. Listar todos com `ghostty +list-themes` quando o binário estiver disponível.
- **`copy-on-select`**. Tirado de anos de iTerm2 — selecionou, já copiou. Para quem nunca usou, parece estranho na primeira hora; depois disso vira reflexo.

## Shell integration — o detalhe que muda o terminal

Linhas pequenas, ganho grande:

```ini
shell-integration = zsh
shell-integration-features = cursor,sudo,title
```

Tecnicamente, *shell integration* é a injeção de sequências de escape **OSC** (Operating System Command) ao redor de cada prompt e cada comando. O Ghostty configura o `precmd_functions` / `preexec_functions` do zsh pra emitir essas marcas. Por baixo:

- **OSC 133** — marca onde começa o prompt, onde termina o prompt, onde começa o output do comando.
- **OSC 8** — hyperlinks navegáveis com ctrl-click.
- **OSC 7** — diretório atual, pra abrir nova janela no mesmo `pwd`.

Por que isso importa na prática:

- **Jumping entre prompts.** `Cmd+Up` / `Cmd+Down` pula direto pro próximo/anterior comando, sem rolagem manual.
- **Seleção semântica.** Selecionar "o último output" deixa de ser arrastar mouse e vira atalho.
- **Hyperlinks de verdade.** `gh pr view --web` ou qualquer URL no output vira clicável (não precisa configurar plugin).
- **Título da janela auto-atualizado.** `cursor`, `sudo`, `title` — cada flag liga uma classe de comportamento. `title` mantém o título refletindo o comando atual (`vim init.lua`, `pytest -k login`).

Detalhe importante: shell integration **não funciona sozinho**. O prompt (`starship`, definido na D1) também precisa cooperar — e o zsh integration do Ghostty cuida da parte do terminal. A parte do prompt vem no Cap. 5.

## O que ficou pendente

Três coisas, pra fechar quando virem:

1. **Tema visual.** Comentado no config até o André escolher.
2. **Fonte com ligaduras.** Vamos cobrir em capítulo dedicado de tipografia.
3. **Status do install.** A primeira execução do `install-ghostty.sh` numa máquina real falhou porque o Flathub não estava servindo o app esperado. O log mora em `code/ghostty/INSTALL-LOG.md`. A correção (qual rota tomar) é decisão de manhã.

## Próximo capítulo

[Capítulo 5 — Shell (zsh)](05-zsh.md): zsh + starship + zoxide + fzf + atuin. A primeira camada *dentro* do container, e a primeira vez que o ambiente fica realmente reproduzível. É também quando o aliás `ghostty` ganha casa permanente.
