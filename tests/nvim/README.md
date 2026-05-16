# Testes da camada Neovim

Esta pasta abriga os specs do editor (camada 3 do TDD do ambiente, conforme
EPIC §9.3). A ferramenta é **plenary.nvim**, que oferece um runner estilo
**busted** (`describe` / `it` / `assert`) dentro do próprio Neovim em modo
headless.

## Status atual

Apenas um spec de *scaffold* existe (`spec/scaffold_spec.lua`). Ele não
exercita nenhuma feature real — apenas confirma que o runner conseguirá
carregar arquivos Lua a partir deste diretório quando chegarmos ao
**Capítulo 11 (Neovim — `init.lua` do zero)**.

## Como vai rodar (a partir do Cap. 11)

1. Adicionar `plenary.nvim` como dependência do nosso `lazy.nvim` no
   `code/nvim/lua/plugins/plenary.lua`.
2. Criar `tests/nvim/minimal_init.lua` — um `init.lua` mínimo que apenas
   carrega plenary, sem o resto da config (mantém testes rápidos e
   determinísticos).
3. Rodar:

   ```bash
   nvim --headless --noplugin \
     -u tests/nvim/minimal_init.lua \
     -c "PlenaryBustedDirectory tests/nvim/spec/ \
         { minimal_init = 'tests/nvim/minimal_init.lua' }"
   ```

   Ou simplesmente:

   ```bash
   scripts/test --nvim
   ```

## Convenções

- Um arquivo por área (`lsp_spec.lua`, `cmp_spec.lua`, `telescope_spec.lua`).
- `describe` em PT-BR ou EN, livre — o leitor humano é quem importa.
- `it` em **EN** (regra geral do projeto para código).
- Specs lentos (> 200ms) ganham tag `@slow` e ficam fora do loop de
  desenvolvimento, rodam só no CI.

## Referências

- plenary.nvim: <https://github.com/nvim-lua/plenary.nvim>
- busted (estilo de assertion): <https://lunarmodules.github.io/busted/>
- EPIC §9.3 — Camada Neovim.
