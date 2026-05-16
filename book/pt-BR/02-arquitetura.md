---
title: "Arquitetura — host vs container, e por quê"
chapter: 2
part: "Fundações"
date: 2026-05-16
status: draft
summary: "A primeira decisão fundadora do watch-me-vim: o que mora no host (Ghostty e Ollama) e o que mora no container (zsh, tmux, Neovim, toolchains). O contrato de comunicação entre os dois mundos e a regra de ouro da degradação graceful."
tags: [arquitetura, docker, host, container, ghostty, ollama, devcontainer]
---

# Arquitetura — host vs container, e por quê

> **TL;DR**
> Host carrega o que precisa de GPU e integração nativa: Ghostty (terminal) e Ollama (inferência). Container carrega o que precisa de isolamento e reprodução: shell, tmux, Neovim, LSPs, toolchains. Comunicação via `docker exec` e `host.docker.internal:11434`. Tudo degrada de forma graceful: com IA cloud, com IA local, ou sem IA nenhuma.

## Motivação

Esta é a **primeira decisão fundadora** do projeto. Antes dela, qualquer outra escolha — qual shell, qual plugin manager, qual modelo de IA — fica solta no ar. A linha host/container define onde cada peça encosta no mundo, quem fala com quem, e quais propriedades cada parte herda (reprodutibilidade, latência, acesso a hardware).

Errar aqui sai caro porque é difícil desfazer depois. Se decidirmos por "tudo no host", perdemos reprodutibilidade. Se decidirmos por "tudo no container", entramos numa briga complicada com GPU passthrough, latência de input e integração de janela. Vamos justificar cada lado da fronteira — não pra ser pedante, mas porque cada parágrafo aqui evita uma refatoração futura.

## O retrato

Antes de discutir, o desenho. É a mesma figura do EPIC §5, com a substância que importa:

```
+--------------------------------------------------------------+
| HOST  (Pop!_OS 22.04, X11, Intel + NVIDIA 4070 Ti 12GB)      |
|                                                              |
|   +--------------+         +----------------------------+    |
|   |   Ghostty    |         |  Ollama                    |    |
|   |  (terminal,  |         |  (LLM server, GPU)         |    |
|   |   GPU-accel) |         |  +----------------------+  |    |
|   +------+-------+         |  | Qwen2.5-Coder-14B    |  |    |
|          |                 |  | DeepSeek-Coder-V2    |  |    |
|          |                 |  +----------------------+  |    |
|          |                 +----------+-----------------+    |
|          | docker exec                | localhost:11434      |
|          v                            ^                      |
|   +-----------------------------------+--------------+       |
|   |  CONTAINER (devcontainer, Debian 12 slim)        |       |
|   |  ----------------------------------------------  |       |
|   |  zsh + starship + zoxide + fzf + atuin           |       |
|   |  tmux                                            |       |
|   |  +--------------------------------+              |       |
|   |  | Neovim                         |              |       |
|   |  |  - LSPs (Py/Go/JS/Bash/Lua...) |--------------+       |
|   |  |  - codecompanion.nvim          |   via HTTP           |
|   |  |  - plenary (testes)            |                      |
|   |  +--------------------------------+                      |
|   |  aider (CLI pair-coding)                                 |
|   |  mise (toolchains: py/go/node/...)                       |
|   |  mounts: ~/dev (rw), ~/.gitconfig (ro), ~/.ssh (ro)      |
|   +----------------------------------------------------------+
|                                                              |
+--------------------------------------------------------------+
```

Dois mundos, uma fronteira clara, um par de canais de comunicação. Vamos dissecar.

## Por que Ghostty fica no host

Ghostty é o terminal. Em 2026, ele virou o representante mais sério do tipo "terminal GPU-acelerado escrito em código novo" (Zig, sem dívidas históricas de toolkits gráficos legados). Roda **fora** do container, no host, por três razões:

**Aceleração GPU direta.** Ghostty desenha glyphs via OpenGL/Metal. Fazer isso dentro de um container exigiria expor `/dev/dri`, lidar com permissões de DRM, e configurar passthrough de hardware gráfico. Possível, mas frágil — e a primeira vez que o driver da NVIDIA atualizar de forma incompatível, o ambiente quebra inteiro.

**Integração nativa com o window manager.** Atalhos do sistema, foco, copy-paste com o X11 (ou Wayland futuro), notificações — tudo isso depende do terminal estar conversando direto com o compositor da máquina. Container adiciona uma camada de indireção que custa caro em ergonomia.

**Latência de input.** Cada caractere digitado precisa ir do kernel pro terminal e voltar como pixel. Pôr um container no meio do caminho adiciona milissegundos imperceptíveis em testes sintéticos, mas perceptíveis quando você digita rápido em vim. Não vamos negociar isso.

**O que isso custa**: a config do Ghostty (`~/.config/ghostty/config`) vive no host, fora do container. Pra manter reprodutibilidade, ela é versionada em `code/ghostty/` no repo e symlinkada de um script de install. Não é tão limpo quanto "tudo no container", mas é o preço justo.

## Por que Ollama também fica no host

Ollama é o servidor de inferência local. Roda os modelos open-weight (DeepSeek-Coder-V2-Lite, Qwen2.5-Coder-14B) na 4070 Ti. Também fica fora do container — e isso é mais polêmico, então vamos justificar com cuidado.

**GPU passthrough no container é viável, mas custa.** Existe `nvidia-container-toolkit`, que expõe `/dev/nvidia*` ao container e permite que processos lá dentro vejam a GPU. Funciona. Mas adiciona uma dependência pesada (precisa do toolkit instalado no host, precisa de versão compatível com o driver, quebra com upgrades de kernel), e atrasa o build da imagem.

**Ollama é um daemon de longa duração.** Ele já vive como service no host (`systemctl --user enable ollama` no Pop!_OS), carrega o modelo na VRAM, e fica disponível em `localhost:11434` pra **qualquer** cliente. Container, IDE de outra máquina, script ad-hoc — todos compartilham o mesmo daemon. Pôr Ollama dentro do container significaria descer o modelo da VRAM toda vez que o container reiniciasse. Inaceitável.

**Separação de papéis.** Ollama é infraestrutura, como Postgres ou Redis. Faz sentido conceitualmente colocá-lo no host (ou num container próprio de serviços), e manter o devcontainer só pro código.

**O que isso custa**: o container precisa **alcançar** o Ollama. Isso é o canal de comunicação que vamos descrever em seguida.

## Por que tudo mais vai no container

Shell (zsh), tmux, Neovim, LSPs, toolchains (`mise` gerenciando Python/Go/Node), CLI de pair-coding (aider), utilitários (fzf, zoxide, atuin, starship) — tudo mora dentro de um container baseado em Debian 12 slim. As razões são as três que justificam Docker em qualquer projeto sério:

**Reprodutibilidade.** O Dockerfile descreve **exatamente** o que precisa estar instalado pro ambiente funcionar. `git clone` mais um comando, e a mesma imagem sobe igual em qualquer x86_64 com Docker. Isso vai ser testado de verdade — ver Princípio 5 do manifesto, e o capítulo de testes da Parte VI.

**Isolamento.** O host fica limpo. Não tem dezenas de `pip install --user` corrompendo o Python do sistema, nem `npm i -g` poluindo o `$PATH`. Quando o container é destruído, o host continua igual. Quando o host quebra, o container ainda funciona em outra máquina.

**Mobilidade.** A mesma imagem roda no desktop, no notebook em viagem, num servidor remoto via SSH com Docker. Não tem "minha config funciona só nessa máquina". A config funciona onde tiver Docker.

**O que isso custa**: latência adicional ao iniciar processos (`docker exec` toma poucos ms), e a necessidade de pensar em mounts pra que arquivos no host (código, SSH key, gitconfig) apareçam dentro do container.

## O contrato de comunicação

Dois canais. Só dois.

**Canal 1: `docker exec`.** Quando o usuário abre o Ghostty e quer entrar no ambiente, um wrapper (`scripts/dev`) executa `docker exec -it watch-me-vim zsh`. Tudo daí pra frente acontece dentro do container: o tmux que o usuário vê, o nvim que ele abre, os processos do LSP. O Ghostty no host é apenas o painel de vidro.

**Canal 2: `host.docker.internal:11434`.** Quando o codecompanion.nvim (rodando dentro do container) quer falar com o Ollama (rodando no host), ele faz HTTP em `host.docker.internal:11434`. Isso é resolvido pelo Docker pra apontar pro gateway do host. Em ambiente de dev usamos `--network host` como atalho (containerização menos pura, mas latência menor) — vamos formalizar a decisão no Capítulo 22.

Para APIs comerciais (Anthropic, OpenAI), o caminho é diferente: o cliente HTTP no container sai pra internet pública. As credenciais (`ANTHROPIC_API_KEY`, `OPENAI_API_KEY`) ficam num `.env` no host, montado read-only no container. Capítulo dedicado a secrets vai detalhar (D11 ainda pendente — ver pendências).

Mounts adicionais: `~/dev` (rw, pra editar código), `~/.gitconfig` (ro, pra preservar identidade), `~/.ssh` (ro, pra git push funcionar). Cada um justificado no Capítulo 7.

## A regra de ouro: degradação graceful

Da arquitetura sai um corolário não-negociável, derivado direto do Princípio 2 do manifesto. O ambiente **deve** funcionar em três regimes distintos:

1. **Com IA cloud.** APIs comerciais configuradas, pair-coding com Claude/GPT, completion top-tier.
2. **Com IA local.** Sem internet ou sem API keys; o ambiente cai pro Ollama transparentemente, pair-coding com Qwen/DeepSeek, qualidade menor mas funcional.
3. **Sem IA nenhuma.** Sem Ollama (sem GPU, ou daemon parado) e sem API keys. Nvim continua editando, LSP continua funcionando, completion via tree-sitter e LSP continua disponível. O ambiente vira "Neovim moderno tradicional" — ainda excelente.

A arquitetura host-vs-container suporta os três cenários **sem refactor**. Container não exige Ollama pra subir. Ollama não exige API keys. APIs comerciais não exigem GPU. Cada peça é desligável.

Isso vai ser testado: o capítulo do TDD vai incluir uma camada E2E que sobe o container **com `ANTHROPIC_API_KEY` zerada e Ollama parado** e verifica que o editor ainda funciona normalmente. Se quebrar, é regressão arquitetural.

## Pendências

- **D11 (secrets management)** continua aberta. Vai entre `.env` simples no host montado read-only (mais simples) e `sops` com chave GPG (mais seguro). Não bloqueia a arquitetura, mas afeta como o canal de credenciais materializa.
- A escolha entre `--network host` e `host.docker.internal` ainda vai ser exercitada no Capítulo 22, quando integrarmos codecompanion com Ollama de verdade. Vamos manter as duas opções vivas até medir latência.
- Não está decidido se o **wrapper `dev`** será bash puro ou Go (afeta dependência: bash já existe em todo lugar, Go precisa de toolchain). Provavelmente bash por simplicidade, mas vai pra capítulo próprio.

## Próximo capítulo

No Capítulo 3 a gente desce mais um nível e olha pro **terreno onde tudo isso vai morar**: Pop!_OS 22.04, sessão X11, drivers NVIDIA. Decisões aparentemente "do host" que na verdade definem o que dá pra fazer no resto da pilha. Por que Pop!_OS? Por que X11 e não Wayland (ainda)? O que a 4070 Ti exige em termos de driver pra Ollama ser feliz? Vamos lá.
