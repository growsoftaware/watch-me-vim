---
title: "Ghostty — o terminal GPU-acelerado que vira porta de entrada"
chapter: 4
part: "Fundações"
date: 2026-05-16
status: draft
summary: >
  Por que escolhemos Ghostty entre os terminais GPU-acelerados de 2026,
  a saga real de instalação (Flathub falhou, snap salvou), primeira
  config minimalista, e o que significa "shell integration" — a parte
  que mais melhora a vida no terminal sem ninguém perceber.
tags: [ghostty, terminal, snap, flatpak, shell-integration, fundacoes]
---

## TL;DR

- Ghostty é o terminal nativo, GPU-acelerado, escrito em Zig por Mitchell Hashimoto.
- Em Linux, o caminho de instalação acabou sendo **snap** (pacote oficial mantido por Ken VanDine / Canonical), depois que o Flathub se mostrou vazio na primeira tentativa.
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

## A saga real da instalação em Linux

O capítulo poderia ter sido escrito de um jeito limpo, do tipo "rode este comando e pronto". Mas o que aconteceu na primeira tentativa foi instrutivo demais pra esconder — então a gente conta a história.

### Tentativa 1: flatpak (não funcionou)

A intuição inicial era usar `flatpak --user`, pelos motivos clássicos:

1. **Não-destrutivo**. `--user` escreve sob `~/.local/share/flatpak`, não toca em `/usr`, não pede `sudo`.
2. **Simplicidade**. Comando único.
3. **Atualização automática**. `flatpak update --user` resolve.

O script `scripts/install-ghostty.sh` foi escrito assumindo esse caminho. Quando executamos pela primeira vez, em 2026-05-16:

```
[install-ghostty] flatpak found: Flatpak 1.14.6
[install-ghostty] Ensuring flathub remote exists at --user scope...
[install-ghostty] Installing com.mitchellh.ghostty from flathub (--user)...
error: Nothing matches com.mitchellh.ghostty in remote flathub
```

Tentamos sete variações de app-id (`com.mitchellh.ghostty`, `org.mitchellh.ghostty`, `dev.mitchellh.ghostty`, `ghostty.terminal`, …) — nenhuma encontrada no Flathub. Log completo em `code/ghostty/INSTALL-LOG.md`. Diagnóstico provável: o pacote nunca foi publicado lá ou foi removido. A intuição estava errada e o livro registra isso.

### Tentativa 2: snap (funcionou)

Continuando a busca: `snap find ghostty` retornou um pacote ativo:

```
Name     Version  Publisher       Notes    Summary
ghostty  v1.3.1   ken-vandine*    classic  A terminal emulator
```

Sinais de confiança:

- **Publisher verificado** (`*` ao lado do nome): Ken VanDine é VP Engineering na Canonical, mantém dezenas de snaps de longa data.
- **License: MIT**, idêntica à do projeto upstream Ghostty.
- **Contact**: aponta pra `https://github.com/ghostty-org/ghostty/discussions` — o canal oficial do próprio projeto. Sinal forte de que upstream conhece (e tolera/endossa) o snap.
- **Atividade**: stable em v1.3.1 (2026-03-15) e edge em v1.3.2 com 805 builds. Não é abandonware.
- **Confinamento `classic`**: necessário pra terminal (precisa de `/dev/pts`, fontes do sistema, keyring). Não é falha de empacotamento — é a única forma sensata.

### Por que não build-from-source com Zig

A página oficial do Ghostty documenta build-from-source como a rota canônica em Linux. A gente não foi nessa rota por dois motivos:

1. **Custo de manutenção**. Instalar Zig na versão certa, manter deps de sistema (`libgtk-4-dev`, `libadwaita-1-dev`, etc), recompilar a cada atualização. Justo num capítulo sobre Zig — não num cuja tese é "agora a gente tem terminal".
2. **O snap é, na prática, build-from-source automatizado por terceiro confiável**. Canonical roda esse pipeline pra gente e entrega o binário.

Build-from-source fica como capítulo opcional caso o snap caia ou o André queira hackear o próprio Ghostty.

## Passo-a-passo de instalação

O script `scripts/install-ghostty.sh` fica simples:

1. Verifica se `snap` existe.
2. Verifica se `sudo` funciona (snap é system-wide).
3. Roda `sudo snap install ghostty --classic` (ou `snap refresh` se já instalado — idempotente).
4. *Smoke-test*: confirma que `ghostty` está no PATH e que `ghostty --version` retorna 0.

Executando:

```bash
$ bash scripts/install-ghostty.sh
[install-ghostty] snap found: snap          2.75.2
[install-ghostty] Installing ghostty (channel=stable, classic confinement)...
ghostty v1.3.1 from Ken VanDine* installed
[install-ghostty] Smoke-testing...
[install-ghostty] ghostty path: /snap/bin/ghostty
[install-ghostty] ghostty version: Ghostty 1.3.1
```

Pra usar o canal `edge` (mais novo, menos testado):

```bash
GHOSTTY_CHANNEL=edge bash scripts/install-ghostty.sh
```

Daí em diante, `ghostty` na linha de comando abre uma janela nova. Sem alias, sem `flatpak run`.

## Primeira config

Ghostty procura config em `$XDG_CONFIG_HOME/ghostty/config` — em geral `~/.config/ghostty/config`. Sob snap em modo `classic`, o caminho é o XDG padrão (snaps classic não isolam o home), o que é uma das razões pragmáticas pra preferir `classic` aqui.

A config que mantemos versionada está em `code/ghostty/config` do repo. A recomendação é fazer um symlink, pra editar a config no repo e ver o efeito ao vivo:

```bash
mkdir -p ~/.config/ghostty
ln -sf "$(pwd)/code/ghostty/config" ~/.config/ghostty/config
```

Versão resumida da config:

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
