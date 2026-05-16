# Testes E2E (workflow)

Camada 4 do TDD do ambiente (EPIC §9.4). Aqui validamos **workflows
inteiros**, ponta a ponta, do jeito que um humano os usaria — não
componentes isolados.

## Ferramenta

**tmux scripting** como primeira escolha:

- `tmux new-session -d` cria sessão headless.
- `tmux send-keys` dispara comandos e teclas.
- `tmux capture-pane` lê o conteúdo da tela.
- `date +%s%N` para medir latência (nanosegundos).

Alternativa, se algum cenário ficar muito difícil: **expect** (Tcl).

Em ambos os casos, o teste é um script Bash que retorna `0` em sucesso,
mensurando o estado real do terminal.

## Status atual

Nada implementado. Esqueleto apenas. Esta camada entra de verdade no
**Capítulo 36 (Workflows E2E com tmux scripting)** e na **M6**.

## Cenários alvo (v1)

1. **Cold start total: Ghostty → docker exec → tmux → nvim deve subir
   em menos de 2 s.**
   - Cronometra `date +%s%N` antes de disparar o `ghostty -e ...` e
     captura o pane assim que detecta o prompt de comando do nvim.
   - Métrica-norte da §13.

2. **Em sessão tmux já viva, `<prefix> e` abre o fzf-edit.**
   - Cria sessão `wmv-e2e`, conecta, envia `<prefix> e`, aguarda
     `capture-pane` mostrar a interface do fzf-lua, valida prompt.
   - Exercita `D6 (fzf-lua)`.

3. **Abrindo arquivo `.py`, o LSP responde em menos de 500 ms.**
   - Dentro de tmux + nvim, edita `tmp.py`, dispara `K` (hover),
     mede tempo até o popup aparecer. Faz `basedpyright` ser exercitado
     de verdade (Cap. 13 + 29).

## Estrutura prevista

```
tests/e2e/
├── README.md               # este arquivo
├── lib/
│   └── tmux_helpers.sh     # wrappers send-keys/capture-pane/wait_for
├── 01_cold_start.sh
├── 02_fzf_edit.sh
└── 03_lsp_hover_py.sh
```

Cada cenário é um script standalone, executável diretamente ou via
`scripts/test --e2e`.

## Por que não pytest / vitest / etc.

A unidade aqui é "fluxo de teclas dispara comportamento observável".
Frameworks de teste de aplicação assumem que existe uma API
programática. No nosso caso, a API é literalmente o terminal — então
ferramentas que conversam com o terminal (tmux/expect) são as
adequadas.

## Referências

- tmux man page, seções `send-keys`, `capture-pane`, `wait-for`.
- EPIC §9.4 — Camada Workflow (E2E).
- EPIC §13 — Métricas de sucesso (cold start < 2s).
