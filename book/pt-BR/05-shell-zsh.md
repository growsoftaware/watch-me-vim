---
title: "Shell — zsh sem oh-my-zsh, com starship, zoxide, fzf e atuin"
chapter: 5
part: "Fundações"
date: 2026-05-16
status: draft
summary: "Por que escolhemos zsh em vez de fish, bash ou nushell; por que recusamos oh-my-zsh e prezto; e as quatro peças que compõem o nosso setup minimalista — starship pro prompt, zoxide pro cd, fzf como primitiva de UX e atuin pro history."
tags: [shell, zsh, starship, zoxide, fzf, atuin, fundacoes]
---

# Shell — zsh sem oh-my-zsh, com starship, zoxide, fzf e atuin

> **TL;DR**
> Escolhemos zsh por ser POSIX-compatível e ter completion poderosa; recusamos oh-my-zsh e prezto porque distros de shell escondem o que cada peça faz; montamos quatro peças (starship, zoxide, fzf, atuin) cada uma com capítulo próprio depois. A config cabe numa página e cada linha tem propósito.

## Motivação

O shell é a primeira coisa que abrimos toda manhã e a última que fechamos à noite. Vai ficar entre nós e a máquina por centenas de horas. Errar aqui é como dormir numa cama desconfortável — não mata, mas dói todo dia.

Já tínhamos decidido no EPIC (D1) que ia ser **zsh + starship + zoxide + fzf + atuin**. Este capítulo é a justificação por extenso dessa decisão e o ponto onde o `.zshrc` real começa a existir no repo. Próximos capítulos vão dissecar cada uma das quatro peças; aqui a gente cobre o conjunto.

Uma coisa importante de ajustar antes: este shell vai rodar **dentro do container Debian 12 slim**. O `.zshrc` mora em `code/shell/` no repo e será montado no container quando chegarmos no Capítulo 6. Por enquanto, escrevemos como se fosse o `~/.zshrc` de um usuário `dev` qualquer.

## Por que zsh

Quatro candidatos sobre a mesa: bash, zsh, fish, nushell. Vamos por eliminação.

**Bash** é o terreno comum de tudo que é shell em Linux. Toda máquina tem. Todo script `#!/bin/bash` roda. Tem custo: completion default é pobre, arrays e tipos são pré-históricos, history não compartilha entre sessões sem ginástica. Como **shell interativo**, deixa muito na mesa. Como **alvo de scripts portáveis**, é insubstituível — e a gente quer continuar escrevendo scripts portáveis.

**Fish** é a tentação. Smart-by-default: autosuggestions inline, syntax highlighting, history navegável, completion gerada de man pages. Tudo funciona sem você configurar nada. Custo: é **non-POSIX**. Scripts que rodam no fish não rodam em mais lugar nenhum, e o contrário também. Cada `if/then/else` tem sintaxe própria. Pra um projeto que valoriza scripts versionados e reprodutíveis, o atrito vira dor.

**Nushell** é fascinante — tudo é tabela estruturada, pipes carregam JSON tipado. Mas é jovem, ecossistema de plugins fino, e exige reaprender comandos básicos. Não é o lugar pra apostar agora.

**zsh** fica num meio-termo confortável: superset do bash o suficiente pra rodar quase qualquer script POSIX, com completion riquíssima (`compinit`), shared history entre sessões (`SHARE_HISTORY`), opções de globbing avançadas (`**`, qualifiers como `*(.om[1])`), e o ecossistema de plugins mais maduro do mundo Unix. É o shell default do macOS desde 2019 — não é exótico.

Um detalhe que pesa: scripts continuam podendo ser escritos em `#!/bin/bash` sem nenhuma penalidade. O zsh fica como shell interativo; quando precisarmos de um script versionado em `scripts/`, ele tem shebang bash e roda em qualquer lugar. Não confundir as duas camadas é metade da batalha.

A decisão é zsh.

## Por que sem oh-my-zsh e sem prezto

Aqui entra a parte chata pra metade dos leitores: vamos recusar as duas "distros" de zsh mais populares — **oh-my-zsh** e **prezto**.

Não é contra a existência delas. Ambas resolvem um problema legítimo: pegar zsh cru e deixar usável em 30 segundos. Pra quem só quer um shell bonito que funciona, é o caminho certo.

O problema é que **abstração escondem o que estamos fazendo**. Oh-my-zsh tem ~300 plugins, cada um aplicando opções, sourcing arquivos, exportando variáveis. Quando algo não funciona, você não sabe se a culpa é do seu config, do plugin A, do plugin B, ou de uma interação entre eles. Pior: você convive anos com configs que nunca leu, herdando convenções que talvez nem façam sentido pro seu uso.

Para um projeto editorial em que **cada decisão vira capítulo**, essa opacidade é veneno. Não dá pra escrever um capítulo honesto sobre "como meu shell funciona" se metade das decisões foi importada de uma framework que ninguém leu inteira.

Tem também um custo de performance que costuma ser invisível. Oh-my-zsh, mesmo com poucos plugins, adiciona algumas centenas de milissegundos no startup de cada shell novo. Aberto cem vezes por dia, isso vira atrito. Zsh cru sobe em dezenas de milissegundos.

Então a gente vai pelo caminho mais comprido e mais didático: **zsh puro**, com config minimalista, comentada em inglês, cada linha justificável. Quem quiser oh-my-zsh depois, instala — sabendo o que tá trocando.

## As quatro peças do setup

Não dá pra ter um shell decente em 2026 só com zsh puro. Faltam coisas. Adicionamos exatamente quatro ferramentas externas — nenhuma a mais.

### Starship — o prompt

[Starship](https://starship.rs) é um prompt escrito em Rust, configurável por um único arquivo TOML, **agnóstico de shell** (funciona em zsh, bash, fish, nushell, powershell).

A escolha alternativa mais óbvia seria **powerlevel10k**. Não é uma má ferramenta — é rápida e bonita. Mas:

- A diferença de velocidade entre p10k e starship em hardware moderno é imperceptível. Em 2020 isso era diferencial; em 2026 não é mais.
- Starship é multi-shell. Se um dia experimentarmos fish ou nushell num side project, o prompt continua o mesmo. P10k é zsh-only.
- TOML é mais legível que o script de wizard do p10k.

Capítulo dedicado depois cobre as escolhas estéticas e o que cada módulo do prompt mostra.

### Zoxide — `cd` que aprende

[Zoxide](https://github.com/ajeetdsouza/zoxide) substitui `cd` por um comando (`z`) que aprende os diretórios que você frequenta. Em vez de digitar `cd ~/dev/watch-me-vim/code/shell`, você digita `z shell` (se for um diretório onde já entrou recentemente).

Parece trivial. Não é. É uma daquelas mudanças que economiza segundos centenas de vezes por dia — e segundos somados, ao longo dos meses, viram horas. Vai ter capítulo próprio depois.

### Fzf — fuzzy finder universal

[Fzf](https://github.com/junegunn/fzf) é um fuzzy finder de linha de comando. A descrição banal é "Ctrl+R bonito" — você aperta Ctrl+R, busca incrementalmente no history, dá Enter. Mas reduzir fzf a isso é perder o ponto.

Fzf é uma **primitiva de UX**. Qualquer lista no terminal pode ser pipada pra ele: arquivos (`fd | fzf`), branches git (`git branch | fzf`), processos (`ps aux | fzf`), pacotes apt (`apt list | fzf`). Vira a peça que outros plugins de outros lugares chamam — `fzf-lua` no Neovim, atalhos no tmux. Aprender fzf bem é aprender uma linguagem nova.

### Atuin — history que vale a pena

[Atuin](https://atuin.sh) substitui o history do shell por um SQLite local com busca rica, sincronização opcional entre máquinas e estatísticas. Aceita uma tese controversa: **history é ativo, não acidente**. Os comandos que você digitou ontem são código que vale a pena revisitar.

Atuin é open-source e o backend de sincronização pode ser **self-hosted**. Por padrão a gente vai usar local-only — sem login, sem servidor, sem dependência de rede. Subir um servidor atuin local entra como pendência pro capítulo dedicado. A pergunta interessante que ele resolve não é "que comando rodei?" mas "que comando rodei nesse diretório, da última vez, que terminou com exit code zero?".

## Filosofia da config

Quatro regras que vamos seguir:

1. **Comentários em inglês.** EPIC §10.1 — código e comentários em EN, sempre.
2. **Cada linha justificável.** Se não consigo explicar por que tá lá, sai.
3. **Sem 200 aliases.** Aliases comuns (`g`, `ll`, `..`) ajudam. Aliases que ninguém lembra que existem são mobiliário morto.
4. **Guards `command -v` em integrações externas.** Se starship/zoxide/fzf/atuin não estiverem instalados, o shell ainda sobe. Falha silenciosa em integração opcional > tela preta no startup.

O `.zshrc` final cabe em menos de 80 linhas úteis. Anexamos a ele dois arquivos sourceados: `aliases.zsh` (atalhos curtos) e `functions.zsh` (funções de produtividade tipo `mkcd`, `extract`, `ports`).

## Pendências

- Decidir se vamos subir um servidor **atuin local** ou ficar só com local-mode. Decisão fica pro capítulo do atuin.
- Plugin de autosuggestions (`zsh-autosuggestions`) e syntax highlighting (`zsh-syntax-highlighting`) — não entraram nessa primeira config porque starship já cobre prompt e fzf cobre history. Reabrir se sentir falta no uso.
- Como exatamente esses arquivos vão entrar no container (mount bind? cópia no Dockerfile? symlink?) — discussão do Capítulo 6.
- Teste bats que valida que `g` expande pra `git` e que `mkcd` cria + entra — entra na Camada Shell de TDD (Cap. 35).

## Próximo capítulo

No Capítulo 6 a gente sai das ferramentas isoladas e começa a costurá-las no **container Debian 12 slim**. Dockerfile do zero, usuário não-root `dev`, mounts pensados. É onde o zsh deste capítulo vai finalmente ter onde rodar.

## Exercício pro leitor

Pegue um `.zshrc` que você herdou de algum dotfiles famoso. Abra. Conte quantas linhas você consegue explicar — sem ler doc, sem chutar. Se for menos de 70%, é candidato a reescrita.
