# Morning TODO — André, bom dia 👋

Lista de coisas que dependem de você pra continuar. Ordenada por dependência.

Leia o `SESSION-LOG.md` primeiro pra entender o que aconteceu durante a noite. As decisões autônomas estão lá (seção "Decisões autônomas") — reverta qualquer uma que você não goste antes de seguir.

---

## 1. ✅ Ghostty instalado (resolvido em 2026-05-17 de manhã)

**O que aconteceu na noite**: flatpak falhou (Flathub não publica Ghostty).
**O que fizemos depois**: descobrimos snap oficial (`ken-vandine*`, verified Canonical, license MIT, contact aponta pra ghostty-org), instalamos com `sudo snap install ghostty --classic`. Versão: **Ghostty 1.3.1**, binário em `/snap/bin/ghostty`, exit 0.

Histórico cronológico em `code/ghostty/INSTALL-LOG.md`. Capítulo 4 reescrito pra contar a saga real (Flathub → snap) em vez de fingir que sempre foi snap. `scripts/install-ghostty.sh` é o novo (snap, idempotente).

**O que ainda falta de você**:
- 👁️ Abrir o Ghostty pelo menos uma vez visualmente (`ghostty` na linha de comando) — só você consegue validar que a janela renderiza bem, fonte está OK, etc.
- (opcional) Linkar a config do repo: `mkdir -p ~/.config/ghostty && ln -sf $(pwd)/code/ghostty/config ~/.config/ghostty/config`
- (opcional) Escolher um tema com `ghostty +list-themes` e descomentar a linha `theme = ...` em `code/ghostty/config`.

---

## 2. 🟡 Validar o devcontainer (3 min)

A imagem `wmv-dev:latest` builda mas o container nunca subiu. Hora de subir:

```bash
cd ~/dev/watch-me-vim
bash scripts/dev
# Você deve cair num zsh dentro do container. Verifique:
#   - starship prompt aparece
#   - cd ~/dev funciona (mount)
#   - alias g (git) funciona
#   - which nvim tmux mise → todos resolvem
#   - mise --version
# Saia com Ctrl+D ou `exit`.
```

Se algo não funcionar como esperado, registre em `code/docker/BUILD-LOG.md` (continue o arquivo).

---

## 3. 🟡 Configurar APIs comerciais (5 min)

Pra ativar o "default cloud" da IA:

```bash
cd ~/dev/watch-me-vim
cp .env.example .env
# Edite .env e adicione:
#   ANTHROPIC_API_KEY=sk-ant-...
#   OPENAI_API_KEY=sk-...
chmod 600 .env  # legível só pra você
```

Lembre: `.env` já está no `.gitignore`, nunca commita.

---

## 4. 🟡 Instalar Ollama no host (10 min, requer sudo)

Pra ter o fallback local funcionando (e ter algo pra mostrar no Cap. 22):

```bash
# Instalação oficial (requer sudo):
curl -fsSL https://ollama.com/install.sh | sh

# Verificar:
ollama --version
systemctl status ollama   # serviço deve estar ativo

# Pull do modelo recomendado pra começar (rápido, ~10GB):
ollama pull deepseek-coder-v2:lite   # 16B MoE, 2.4B ativos

# Teste:
ollama run deepseek-coder-v2:lite "write a python function that reverses a list"
```

Quando quiser o de qualidade (Cap. 23):
```bash
ollama pull qwen2.5-coder:14b   # ~10GB, melhor qualidade
```

---

## 5. 🟢 Revisar os capítulos escritos (~1h, em sessão de pair-coding comigo)

5 capítulos foram escritos pelos agents durante a noite. Eles estão em `book/pt-BR/`:

- `01-manifesto.md` (1466 palavras)
- `02-arquitetura.md` (1628 palavras)
- `03-pop-os-x11.md` (1202 palavras)
- `04-ghostty.md` (1440 palavras) — **revisar pesado**, escrito assumindo flatpak; pode precisar reescrita parcial
- `05-shell-zsh.md` (1506 palavras)

**Como fazer a revisão comigo**: abre cada um, lê em voz alta (sério), marca o que não soa como você. Volta aqui no chat com a lista e a gente reescreve junto. **A voz autoral é tua** — eu só dou estrutura e revisão de linguagem.

---

## 6. 🟢 Próximos capítulos a escrever (você escreve, eu reviso)

Conforme cronograma do EPIC §11/§14:

**M2 (semanas 3-4)**:
- Cap. 6 — Docker e devcontainer (base + Dockerfile do zero)
- Cap. 7 — Mounts, usuário não-root, secrets
- Cap. 8 — GPU passthrough (mas Ollama no host, então capítulo mais curto)
- Cap. 9 — tmux do zero
- Cap. 10 — mise (toolchain)

Sugiro a gente começar pelo Cap. 6 amanhã, agora que o Dockerfile real está no repo pra você dissecar.

---

## 7. 🟢 Decisões ainda pendentes

Só **D11 — Secrets management** continua aberta no EPIC §15:
- Opções: `.env` simples (já em uso na DA-4) → `sops` na M6, ou `pass`, ou outra.
- Não bloqueia nada agora. Decidir antes do Cap. 7.

---

## 8. 🟢 Limpeza opcional

Coisas que dá pra fazer/mudar quando quiser:

- **Mudar org/user do repo**: hoje está em `growsoftaware/watch-me-vim`. Se quiser mover pra conta pessoal: `gh repo transfer growsoftaware/watch-me-vim <seu-user>`.
- **Tornar repo privado por um tempo**: `gh repo edit growsoftaware/watch-me-vim --visibility private`.
- **Ajustar a licença**: se CC-BY-SA for restritivo demais, troque pra CC-BY-4.0 antes do primeiro divulgar (M7).

---

## Como contatar de manhã

Cole no chat o que quer revisitar primeiro. Sugestão de ordem:
1. Resolver Ghostty (escolha entre A/B/C/D acima)
2. Subir devcontainer e validar
3. Revisar Cap. 1 (Manifesto) comigo — capítulo mais importante e mais curto pra começar

Bom dia 👋
