---
title: "Pop!_OS e a sessão X11 — o terreno onde construímos"
chapter: 3
part: "Fundações"
date: 2026-05-16
status: draft
summary: >
  O sistema operacional, a sessão gráfica e a GPU híbrida que sustentam o
  watch-me-vim. Por que Pop!_OS 22.04 LTS, por que ainda X11 em 2026, e
  como essa escolha de host molda decisões de arquitetura mais à frente
  (Ghostty no host, Ollama no host, container só pro resto).
tags: [pop-os, linux, x11, nvidia, gpu, fundacoes]
---

## TL;DR

- Host: Pop!_OS 22.04 LTS, kernel 6.17, sessão X11.
- GPU híbrida: Intel iGPU + NVIDIA RTX 4070 Ti 12 GB, driver 580.x, CUDA 13.
- X11 (não Wayland) por compatibilidade com NVIDIA+Optimus e ferramentas legadas — a maioria do livro também rodaria em Wayland.

---

## Por que Pop!_OS 22.04 LTS

A escolha de distro é uma daquelas decisões que parecem pequenas até a primeira semana de uso real. Pop!_OS é Ubuntu 22.04 com algumas correções de fábrica que importam pra quem tem GPU NVIDIA: ela vem com duas imagens de instalação (uma com driver proprietário pré-instalado), `pop-shell` no GNOME pra tiling razoável, e o `system76-power` lidando com a alternância iGPU↔dGPU sem precisar editar nada à mão.

Para o watch-me-vim, os critérios foram três:

1. **Estabilidade**. Uma LTS baseada em Ubuntu 22.04 (codinome `jammy`) garante repositórios maduros até 2027. A gente não quer que o sistema operacional seja a parte que quebra no meio de uma sessão de escrita.
2. **Drivers NVIDIA bem suportados**. O instalador do Pop! já entrega o driver proprietário funcionando — sem `sudo ubuntu-drivers autoinstall`, sem nouveau quebrando o login, sem dual-boot acidental.
3. **Familiaridade do autor**. Esse é o sistema que o André usa há anos. Trocar de distro pra escrever sobre o ambiente seria adicionar uma variável independente que não interessa pro livro.

Verificando a versão no terminal:

```bash
$ cat /etc/os-release | head -5
NAME="Pop!_OS"
VERSION="22.04 LTS"
ID=pop
ID_LIKE="ubuntu debian"
PRETTY_NAME="Pop!_OS 22.04 LTS"
```

O kernel é um detalhe da System76 — eles mantêm uma série mais recente do que a do Ubuntu jammy puro, justamente pra suportar hardware NVIDIA novo. Aqui:

```bash
$ uname -r
6.17.9-76061709-generic
```

Kernel 6.17 num sistema "22.04" não é contradição — é o jeito do Pop! de manter base estável e ponta de lança ao mesmo tempo.

## X11 vs Wayland em 2026 — por que ainda X11

Em 2026, Wayland já é o padrão de fato em GNOME, KDE, Sway, Hyprland. A maioria dos compositors maduros recomenda Wayland por padrão. E mesmo assim, esta máquina roda X11 — e a gente vai manter X11 pelo livro inteiro.

Três motivos:

**1. NVIDIA + Optimus + 2026 = X11 ainda é o caminho de menor resistência.**
O driver proprietário da NVIDIA suporta Wayland há tempos, e melhorou muito desde o `nvidia-driver-545`. Mas em laptops com gráficos híbridos Intel + NVIDIA (Optimus), o suporte continua imperfeito. Tearing residual em vídeo, screen-sharing inconsistente em apps Electron, glitches ocasionais com GBM em alguns aplicativos. Nada que impeça o uso — só não vale o atrito como base de um livro técnico que precisa ser reproduzível.

**2. Ferramentas legadas ainda assumem X11.**
`xdotool`, `xclip`, `xrandr`, `xprop`, `wmctrl`, vários gravadores de tela e ferramentas de automação — todas têm equivalente Wayland (`wtype`, `wl-clipboard`, `wlr-randr`), mas a documentação espalhada em blogs, dotfiles e Stack Overflow ainda majoritariamente assume X11. Como o objetivo é construir e ensinar, escolhemos a plataforma com mais material acumulado.

**3. Inspeção e debug do ambiente são triviais em X11.**
`xev`, `xwininfo`, `xprop` — três utilitários que tornam questões como "qual a classe da janela do Ghostty?" ou "que keycode esse atalho dispara?" pesquisáveis em três segundos. Em Wayland, isso depende do compositor e da disposição de cada um pra implementar protocolos de inspeção.

Verificar a sessão atual:

```bash
$ echo $XDG_SESSION_TYPE
x11
```

**Importante**: a maior parte do que vamos construir — devcontainer, nvim, tmux, Ollama, codecompanion, aider — funcionaria igual em Wayland. As exceções específicas vão ter nota lateral nos capítulos onde aparecem.

## GPU híbrida — Intel iGPU + NVIDIA 4070 Ti

A configuração de hardware é deliberadamente "pé no chão pra IA local em 2026": laptop com Intel integrada pro dia-a-dia e RTX 4070 Ti 12 GB pra trabalho pesado.

```bash
$ lspci | grep -i -E 'vga|3d|display'
00:02.0 VGA compatible controller: Intel Corporation Device a780 (rev 04)
01:00.0 VGA compatible controller: NVIDIA Corporation Device 2782 (rev a1)
```

E o estado do driver e da VRAM:

```bash
$ nvidia-smi
NVIDIA-SMI 580.159.03   Driver Version: 580.159.03   CUDA Version: 13.0
NVIDIA GeForce RTX 4070 Ti      718MiB / 12282MiB     P8     8W / 285W
```

12 GB de VRAM é exatamente o sweet spot pra modelos de código atuais — encaixa Qwen2.5-Coder-14B em Q5_K_M com folga, e Codestral-22B em Q4_K_M no limite. Isso volta a aparecer no Cap. 22-23.

Para o watch-me-vim, essa GPU híbrida tem duas implicações:

**Ghostty (host) → renderização.** O terminal é GPU-acelerado. Em laptops Optimus, isso na prática significa que ele renderiza pela Intel (que é quem está conectada ao display interno em X11), com a NVIDIA dormindo em P8 (idle). Quem realmente puxa a 4070 Ti pra trabalhar é a inferência local.

**Ollama (host) → inferência local.** Ollama enxerga a NVIDIA via CUDA e roda os modelos diretamente nela. Como vive no host, não há `nvidia-container-toolkit`, não há `--gpus all`, não há nenhuma camada de passthrough. É a NVIDIA do jeito que ela é mais rápida: nativa.

## E o container, então?

Aqui está a chave de toda a arquitetura — repetida do Cap. 2 porque é a coisa que mais confunde leitores acostumados a "tudo no devcontainer":

- **Host**: tudo que precisa de GPU ou integração nativa com o sistema gráfico — **Ghostty** e **Ollama**.
- **Container**: tudo que precisa de isolamento e reprodução — zsh, tmux, nvim, LSPs, mise, aider.

O container nem precisa enxergar a GPU. Ele fala com o Ollama via HTTP em `host.docker.internal:11434`. Por isso, mesmo tendo o NVIDIA Container Toolkit instalado no host (por hábito, e pra testes pontuais), a gente *não* depende dele no caminho crítico. O passthrough de GPU virou um problema arquitetural resolvido — não um problema de configuração.

Isso vai ficar tangível no Cap. 6 (Dockerfile) e no Cap. 8 (que originalmente seria "GPU passthrough" e vai ser reescrito como "por que escolhemos não passar a GPU").

## Como verificar tudo, de uma vez

Útil pra reproduzir em outra máquina e comparar:

```bash
# Distro e versão
cat /etc/os-release | grep -E '^(NAME|VERSION|VERSION_CODENAME)='

# Kernel
uname -r

# Sessão gráfica
echo "$XDG_SESSION_TYPE"

# GPUs presentes
lspci | grep -i -E 'vga|3d|display'

# Driver NVIDIA e VRAM
nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv
```

Se o `XDG_SESSION_TYPE` retornar `wayland` na sua máquina, não pare a leitura — a maior parte do livro segue funcionando. Quando uma decisão específica depender de X11, vamos sinalizar.

## O que ficou pendente

Nada de configuração explícita aqui — este capítulo é fotografia do terreno, não construção. A primeira coisa que a gente *vai instalar* aparece no próximo capítulo.

## Próximo capítulo

[Capítulo 4 — Ghostty](04-ghostty.md): instalar e configurar o terminal GPU-acelerado que serve como porta de entrada pro resto do ambiente. Vai ser a primeira vez que executamos um script do repo numa máquina real.
