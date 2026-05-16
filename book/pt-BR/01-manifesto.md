---
title: "Manifesto — por que existir"
chapter: 1
part: "Fundações"
date: 2026-05-16
status: draft
summary: "Os sete princípios inegociáveis do watch-me-vim, a honestidade sobre a virada da v0.1 para v0.2, os três papéis distintos de IA neste projeto, e por que aplicar TDD ao próprio ambiente de desenvolvimento."
tags: [manifesto, principios, fundacoes, ia, tdd, opensource]
---

# Manifesto — por que existir

> **TL;DR**
> Construímos um ambiente de desenvolvimento que funciona offline e sem nenhuma assinatura, mas fica melhor quando há APIs comerciais à mão. IA não é adorno — é o coração. Toda config tem teste, toda decisão vira capítulo. Sete princípios inegociáveis; quem conflita justifica.

## Motivação

Antes de escrever uma única linha de Lua, antes de instalar o primeiro pacote no container, antes de abrir o Ghostty pela primeira vez, precisamos combinar **por que** estamos fazendo isso. Sem manifesto, qualquer decisão técnica vira chute. Com manifesto, cada decisão tem um filtro: passou pelos sete princípios? Então segue. Não passou? Justifica explicitamente, ou volta.

Este capítulo não é decorativo. Ele é o instrumento que vai parar a próxima vez em que estivermos prestes a adicionar uma dependência só porque "todo mundo usa", ou em que vamos pular um teste "só dessa vez porque é simples". Manifesto é o jeito mais barato de não trair a própria intenção meses depois.

## Sete princípios, em prosa

### 1. Opensource-first, comercial-aware

Toda escolha começa olhando para o que é aberto. Não por purismo ideológico — por **substrato**. Software open-source tem auditoria pública, fork possível, e sobrevive à empresa que o criou. APIs comerciais (Anthropic, OpenAI) entram como **ferramentas adicionais**, nunca como base obrigatória.

Em 2026, isso é menos óbvio do que parece. A pressão pra fechar tudo em produtos SaaS aumentou: editores que viraram serviço, ferramentas de IA que só funcionam via API proprietária, runtimes que cobram por seat. O contrapeso open continua existindo — Neovim, zsh, tmux, Docker, Ollama, llama.cpp — mas precisa de cuidado pra não ficar relegado a backup.

**O que viola este princípio**: escolher Cursor como editor primário, porque uma empresa pode mudar o preço amanhã e o fork não é viável. Escolher GitHub Copilot como única fonte de completion, porque o substrato (modelo, contexto, política) é caixa-preta.

### 2. Sem dependência obrigatória de assinatura

O ambiente é **completamente usável offline e sem nenhuma API key configurada**. Edição, LSP, completion, navegação, testes, debugger — tudo funciona sem IA externa.

Por que isso importa agora? Porque assinatura virou o modelo de monetização padrão, e devs acumulam mensalidades sem perceber. Mais grave: tornam-se inúteis quando a internet cai, quando viajam, quando o cartão recusa. Um ambiente de dev profissional não pode ficar inoperante por um problema de cobrança.

APIs comerciais **amplificam** o ambiente. Não o tornam viável. Essa é a diferença.

**O que viola este princípio**: um plugin de completion que depende de auth de um serviço pra abrir o buffer. Um script de build que falha se não houver `OPENAI_API_KEY` exportada.

### 3. IA é o coração, não o adorno

Pair-coding é tão central quanto o editor. Em 2026, programar sem assistência conversacional virou exceção entre devs sêniores — e a gente abraça isso sem culpa. O que recusamos é o lock-in de **uma** IA.

Por isso o ambiente reconhece **três papéis distintos**:

- **Bootstrap**: Claude Code (Opus 4.7), o coach que tá montando o watch-me-vim junto com o André. Existe enquanto estamos construindo. Some quando o ambiente fica pronto.
- **Default — Daily Cloud**: Claude (Sonnet/Opus) e ChatGPT (GPT-4/5) como pair-coding diário. Melhor qualidade hoje, custo controlado, switch fácil entre os dois.
- **Fallback — Daily Local**: Ollama com DeepSeek-Coder-V2-Lite e Qwen2.5-Coder-14B na RTX 4070 Ti. Offline, privado, custo zero depois da eletricidade.

O switch entre os três é **uma keymap** (`<leader>am`). Sem reabrir editor, sem editar config, sem cerimônia. Se um cai, o outro entra.

**O que viola este princípio**: ter IA presa a um único provider sem rota de fuga. Ou — pior — ter três providers configurados mas com três UXs distintas, cada um exigindo um workflow diferente.

### 4. TDD para o próprio ambiente

Aqui o projeto faz uma aposta incomum: vamos aplicar **test-driven development** à própria configuração de dev. Isso não é normal. A maioria dos dotfiles do mundo é um amontoado de arquivos que "tava funcionando ontem".

Por que insistir nisso? Porque config **é software**. Tem entrada (estado do sistema), saída (comportamento esperado), e regressão silenciosa quando ninguém olha. Software sem teste é dívida. Config sem teste é dívida que vai cobrar juros na pior hora — geralmente no setup numa máquina nova, às duas da manhã, antes de uma apresentação.

Quatro camadas, que vamos detalhar no Capítulo 33 em diante: container (bats + healthcheck), shell (bats), Neovim (plenary.nvim), workflow E2E (tmux scripting). Cada uma com seu escopo. Todas no CI.

**O que viola este princípio**: adicionar um alias no `.zshrc` sem um teste que verifica que ele expande corretamente. Trocar plugin manager do Neovim sem um teste que prova que o startup continua abaixo de 100 ms.

### 5. Reproduzibilidade total

`git clone` mais um comando, qualquer máquina x86_64 com Docker, e o ambiente sobe idêntico. GPU NVIDIA acelera Ollama; sem ela, modelos locais ficam mais lentos, mas APIs comerciais e o resto do ambiente seguem intactos.

Isso impõe disciplina: nada é instalado "à mão na minha máquina e depois eu lembro". Tudo passa pelo Dockerfile, pelo `mise`, ou por um script versionado. Se a minha 4070 Ti queimasse amanhã e eu comprasse uma máquina nova, o ambiente sobe em menos de 15 minutos.

**O que viola este princípio**: configurar algo via `apt install` direto no host sem documentar. Manter um `.zshrc` que depende de um binário compilado localmente que nunca foi descrito em lugar nenhum.

### 6. Documentação é cidadã de primeira

A cada decisão técnica corresponde **um capítulo**. Não escrever o capítulo equivale a não fazer merge. Essa é a regra dura, e ela é o motivo de o livro existir junto ao código no mesmo monorepo.

A consequência prática: o projeto progride na velocidade da escrita. Isso vai parecer lento. Não é. É a velocidade certa pra construir algo que **outras pessoas** vão conseguir entender e adaptar — incluindo o próprio autor daqui a seis meses, quando a memória curta tiver evaporado.

**O que viola este princípio**: um commit de feat sem um capítulo (ou trecho de capítulo) que justifica a decisão. Documentação tratada como "vou escrever depois".

### 7. Pair-coding como modo padrão

Tanto durante a construção quanto no produto final. O fluxo solo é exceção, não regra. Durante a construção, o pair é o Claude Code. No produto pronto, o pair pode ser a IA cloud, a IA local, ou um humano via Live Share (capítulo futuro). O ponto é: o ambiente nasce **para conversar**.

## A virada da v0.1 para v0.2: confissão honesta

A primeira versão deste manifesto, escrita poucas horas antes desta, dizia outra coisa. A v0.1 era purista: **100% opensource, zero assinatura**. O projeto se posicionava como "fuja-do-Cursor-e-do-Copilot". Era um slogan limpo.

Não durou um dia.

Quando sentamos pra escolher os modelos de pair-coding e comparamos honestamente Claude Opus 4.7 e GPT-5 contra Qwen2.5-Coder-14B rodando na 4070 Ti, ficou difícil sustentar a postura. Os modelos comerciais ainda têm vantagem clara em raciocínio multi-step e qualidade de código. Forçar exclusividade local resultaria num ambiente que o próprio autor não usaria no dia-a-dia — o que destrói toda a premissa de "ambiente real, usado de verdade".

A v0.2 reformulou: **opensource-first, comercial-aware**. O ambiente continua funcionando sem nenhuma assinatura. Mas reconhece que, hoje, APIs comerciais oferecem amplificação significativa. Documentar isso honestamente é mais útil que esconder debaixo de um manifesto que ninguém seguiria.

Custo editorial: saímos da categoria "fuja-de-assinaturas" (rara, diferenciada) e entramos em "ambiente híbrido com switch transparente" (mais povoada, mas ainda pouco coberta em PT-BR com TDD e livro estruturado). Tudo bem. Diferenciação por honestidade é mais sustentável que por slogan.

## Pendências

- O capítulo do **secrets management** (D11) ainda está em aberto. Vai entre `.env` simples no host (v1) e `sops` com chave GPG (M6). Não bloqueia, mas afeta como o Princípio 5 (reprodutibilidade) se materializa.
- A política de **custo transparente** — cada capítulo reportar quanto gastou em token — está acordada no EPIC §8.2 mas ainda não tem formato definido (planilha? linha no frontmatter? statusline?).
- Falta decidir se o **Princípio 7** (pair-coding como modo padrão) merece um capítulo próprio ou se fica diluído na Parte IV.

## Próximo capítulo

No Capítulo 2 vamos descer do manifesto pra primeira decisão arquitetural concreta: **o que mora no host e o que mora no container**. Essa fronteira é o esqueleto sobre o qual todo o resto vai pendurar — terminal, shell, editor, IA, toolchains. Errar aqui é caro, então vamos justificar cada lado da linha.
