# Ghostty install log

Log da primeira execução do script `scripts/install-ghostty.sh` numa
máquina real (Pop!_OS 22.04, host do watch-me-vim).

## Resumo

**Status:** FALHA. O ID de app `com.mitchellh.ghostty` **não foi encontrado**
no remote `flathub` no momento da execução, tanto no escopo `--user` quanto
no `--system`.

**Decisão:** documentar e seguir em frente, conforme combinado no plano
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
