# Ghostty install log

Histórico cronológico das tentativas de instalar Ghostty no host (Pop!_OS 22.04).
Mantemos a falha original e o sucesso seguinte — não reescrevemos a história.

## Resumo executivo

**Status atual:** ✅ INSTALADO via snap em 2026-05-17. `ghostty 1.3.1` em `/snap/bin/ghostty`.

**Histórico:**
1. 🔴 **2026-05-16** — tentativa via `flatpak --user`: FALHOU (Flathub não publica Ghostty).
2. ✅ **2026-05-17** — tentativa via `snap install`: SUCESSO (publisher verificado Canonical).

---

## Tentativa 1 — flatpak --user (FALHA)

**Status:** FALHA. O ID de app `com.mitchellh.ghostty` **não foi encontrado**
no remote `flathub` no momento da execução, tanto no escopo `--user` quanto
no `--system`.

**Decisão na hora:** documentar e seguir em frente, conforme combinado no plano
da noite. André resolve manualmente — provavelmente trocando pra
build-from-source com Zig ou outro canal de distribuição.

## Ambiente

| Campo | Valor |
|---|---|
| Data | 2026-05-16 |
| Host | Pop!_OS 22.04 LTS |
| Kernel | 6.17.9-76061709-generic |
| Sessão | X11 |
| Flatpak | 1.14.6 |
| Usuário | ndr |

## Execução

**Comando rodado:**

```bash
bash /home/ndr/dev/watch-me-vim/scripts/install-ghostty.sh
```

**Janela de tempo:** `2026-05-16T04:28:02-03:00` → `2026-05-16T04:28:04-03:00`
(2 s até falhar).

**Exit code:** `1`.

**Output completo:**

```
[install-ghostty] flatpak found: Flatpak 1.14.6
[install-ghostty] Ensuring flathub remote exists at --user scope...
[install-ghostty] Installing com.mitchellh.ghostty from flathub (--user)...
Looking for matches…
error: Nothing matches com.mitchellh.ghostty in remote flathub
```

## Verificações pós-falha

### `flatpak list --user | grep -i ghostty`

```
(vazio — nenhuma versão de Ghostty instalada)
```

### `flatpak run com.mitchellh.ghostty --version` (e variações)

Todas as três tentativas retornaram o mesmo erro:

```
error: app/com.mitchellh.ghostty/x86_64/master not installed
```

(Tentativas: `--version`, `+version`, `--help`.)

### Tamanho ocupado

```
du -sh ~/.local/share/flatpak/app/com.mitchellh.ghostty
# => diretório não existe (nada foi baixado)
```

### Remotes configurados

```
$ flatpak remotes --user
flathub

$ flatpak remotes --system
flathub
```

Os dois remotes existem e apontam pro Flathub padrão. O script garantiu o
remote `--user` antes de tentar a instalação; isso funcionou.

### Busca direta no Flathub

```
$ flatpak --user search ghostty
No matches found

$ flatpak --system search ghostty
No matches found

$ flatpak --user remote-info flathub com.mitchellh.ghostty
error: Error searching remote flathub: Can't find ref com.mitchellh.ghostty
```

Nem por busca textual (`ghostty`), nem pelo app-id exato, o Flathub
retorna o pacote. Isso é o que provoca a falha — o app simplesmente não
está publicado nesse remote no momento.

## Análise (sem agir)

Hipóteses ordenadas por probabilidade. **Nenhuma foi verificada** — fica
pro André investigar de manhã.

1. **Ghostty ainda não está publicado no Flathub.** O assunto vinha sendo
   discutido upstream (Ghostty é projeto recente, Zig, mantenedor único).
   O EPIC anota o app como "confirmado disponível", mas a busca de hoje
   indica o contrário — pode ter sido removido, renomeado, ou nunca ter
   sido publicado de fato.
2. **App-id diferente do esperado.** Pode estar publicado sob outro ID
   (ex: `dev.mitchellh.ghostty`, `org.ghostty.Ghostty`). Valeria conferir
   na página oficial de instalação do Ghostty.
3. **Remote não sincronizado.** Pouco provável (busca system+user falhou
   igual), mas `flatpak update --appstream --user` pode forçar refresh.

## Próximas opções (decisão do André)

Sem agir — só listando o que está sobre a mesa:

- **A.** Esperar publicação oficial no Flathub e re-rodar o script como está.
- **B.** Trocar pra outro canal: snap (se existir), tarball oficial do
  GitHub releases, ou build-from-source com Zig.
- **C.** Ajustar o app-id no script se descobrir que ele mudou.

O capítulo 4 (`book/pt-BR/04-ghostty.md`) está escrito com base no plano
flatpak --user; se a rota mudar, ele precisa ser revisitado.

---

## Tentativa 2 — snap install (SUCESSO)

**Data**: 2026-05-17 ~04:42 BRT.
**Comando**: `sudo snap install ghostty --classic` (via `scripts/install-ghostty.sh` reescrito).
**Exit code**: 0.

### Por que snap, e não outras alternativas

Antes de instalar, varremos as opções restantes em paralelo:

| Canal | Resultado |
|---|---|
| `apt-cache search ghostty` | Vazio |
| `flatpak --user search ghostty` (após `flatpak update --appstream`) | "No matches found" |
| 7 app-ids alternativos no Flathub (`org.mitchellh.ghostty`, `dev.mitchellh.ghostty`, `org.ghostty.Ghostty`, …) | Todos "not found" |
| GitHub Releases (`ghostty-org/ghostty`) | Só macOS prebuilt + source tarball; sem AppImage/deb pra Linux |
| `snap find ghostty` | ✅ **Encontrado: `ghostty v1.3.1` por `ken-vandine*`** |

### Auditoria do snap antes de instalar

```
name:      ghostty
publisher: Ken VanDine*    (* = verified by Canonical)
license:   MIT             (matches upstream)
contact:   https://github.com/ghostty-org/ghostty/discussions    (official channel)
channels:
  latest/stable:    v1.3.1                2026-03-15  142MB classic
  latest/edge:      1.3.2-main-+0071971   2026-05-15  145MB classic
```

Sinais de confiança que pesaram:
- Publisher verificado (Ken VanDine = VP Engineering Canonical).
- License MIT idêntica ao upstream.
- Campo `contact` aponta pro repositório oficial — sinal forte de que upstream conhece esse pacote.
- Edge channel ativo (build 805, atualizado dia anterior à instalação).

### Saída da instalação

```
$ sudo snap install ghostty --classic
ghostty v1.3.1 from Ken VanDine* installed

$ which ghostty
/snap/bin/ghostty

$ ghostty --version
Ghostty 1.3.1

$ snap list ghostty
Name     Version  Rev  Tracking       Publisher     Notes
ghostty  v1.3.1   718  latest/stable  ken-vandine*  classic
```

### Re-execução do script (idempotência verificada)

Segunda execução de `scripts/install-ghostty.sh` na mesma máquina:

```
[install-ghostty] snap found: snap          2.75.2
[install-ghostty] ghostty already installed. Refreshing...
snap "ghostty" has no updates available
[install-ghostty] Smoke-testing...
[install-ghostty] ghostty path: /snap/bin/ghostty
[install-ghostty] ghostty version: Ghostty 1.3.1
```

Exit 0. Idempotência confirmada — re-executar não quebra nem duplica nada.

### Caminhos relevantes

- Binário: `/snap/bin/ghostty`
- Mountpoint do snap: `/snap/ghostty/718/`
- Config esperada: `~/.config/ghostty/config` (snap classic respeita o XDG padrão)
- Repo: `code/ghostty/config` — fazer symlink antes do primeiro launch:
  ```bash
  mkdir -p ~/.config/ghostty
  ln -sf "$(pwd)/code/ghostty/config" ~/.config/ghostty/config
  ```

### O que está pendente

- **Launch visual ainda não testado.** O snap binário existe, mas abrir uma janela Ghostty real precisa do display do André. Validação visual é responsabilidade humana — vai pro MORNING-TODO §2.
- **Theme listing**: `ghostty +list-themes` quando o André quiser escolher um (a config tem `theme` comentado).
- **Fontes Nerd**: a config tem `font-family` comentado por padrão; instalar JetBrainsMono Nerd Font vira capítulo dedicado.
