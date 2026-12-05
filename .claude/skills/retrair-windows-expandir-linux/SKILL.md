---
name: retrair-windows-expandir-linux
description: Ciclo completo de migração de espaço do Windows para o Linux no pc-enhancement — retrair uma NTFS pelo Manjaro (ntfsresize), pedir a verificação no Windows, expandir o destino Linux e registrar no repositório. Use para "retrair/encolher Windows C/D/E", "expandir Jogos HDD/SSD" ou "dar espaço do Windows ao sistema".
---

# retrair-windows-expandir-linux

## Conjuntos (sempre **um** por vez, nunca mais de um)
| Conjunto | Retrai | Expande | Disco (serial) | Como |
|---|---|---|---|---|
| **E** | Windows E (`part 2`) | Jogos HDD, `vg-hdd/jogos` | WDC HDD `WD-WXM2AA0DJSKK` | `pvcreate` + `vgextend` + `lvextend -r` |
| **D** | Windows D (`part 2`) | Jogos SSD, `vg-ssd/jogos` | Kingston 960 `50026B778530A57D` | idem |
| **C** | Windows C (`part 3`) | sanderson-gaming-pc, btrfs `/` | Kingston 480 `50026B76830FFA08` | nova partição + `btrfs device add /` |

- **C é sempre o último**: pode quebrar o Windows (disco de boot; partição de recuperação no fim do disco; pontos de restauração podem se perder). Só depois de E e D, e com aviso explícito desses riscos antes do "ok".
- No C, a lacuna fica entre o C: e a EFI do Linux (`sdb5`), não no fim do disco. Os scripts acham a lacuna pela posição no disco.
- O dono diz o conjunto e quantos GiB. Se não disser, perguntar.

## Trava
`ls RETRAIR-*.md` na raiz do repositório. Se houver um, **retomar esse** na fase marcada e recusar começar outro conjunto.

## Fases
Scripts em `.claude/skills/retrair-windows-expandir-linux/` (`$K`), monitor em `.claude/skills/monitor-progresso/` (`$M`). Rodam como root via `pkexec bash …` com caminhos absolutos (o `pkexec` não roda script sem `+x`). Logs e backups vão para `cache/`.

1. **Simulação (só leitura)**: `pacman -Q ntfsprogs`. Depois rodar, com o `monitor-progresso` (o `--info` no HDD demora):
   `pkexec bash $M/executar.sh $PWD/cache/simular-<X>-<data>.log -- bash $K/retrair-ntfs.sh --conjunto <X> --gib <N> --simular`
   Ler com `bash $M/resumo.sh cache/simular-<X>-<data>.log 30`. Se o mínimo do `ntfsresize` não permitir o valor, **parar e reportar** (não reduzir sem o dono decidir). Criar o `RETRAIR-<X>.md` a partir de `modelo-retrair.md`, trocando `{CONJ} {GIB} {DESTINO} {DATA}`, `{CHKDSK}` = `chkdsk X: /f /x` (no C: `chkdsk C: /f` e aceitar agendar no boot) e `{EXTRA_C}` (no C: conferir boot, `reagentc /info` e pontos de restauração; nos outros, apagar a linha). Mostrar o resultado e pedir o **"ok" explícito** (README, Regras 2 e 5).
2. **Retrair** (só com o "ok"): abrir o monitor (`bash $M/abrir.sh cache/retrair-<X>-<data>.log`) e então:
   ```bash
   pkexec systemd-run --unit retrair-<x> --collect systemd-inhibit --what=sleep:shutdown:idle --who=retrair-<x> --why="ntfsresize" \
     bash $M/executar.sh $PWD/cache/retrair-<X>-<data>.log -- bash $K/retrair-ntfs.sh --conjunto <X> --gib <N>
   ```
   **Nunca interromper.** No HDD SMR, a realocação leva de dezenas de minutos a horas.
3. **Pedido de verificação no Windows**: anotar o resultado no `RETRAIR-<X>.md` e marcar a fase 2. Diário, commit e push. Dizer ao dono para reiniciar no Windows; a sessão de lá segue o bloco do arquivo e faz o push.
4. **Expandir** (de volta no Linux): `git pull`. Só seguir se o arquivo tiver a fase 3 marcada, sem erros. Rodar `bash $K/expandir-linux.sh --conjunto <X> --conferir` (sem root), e depois `pkexec bash $M/executar.sh $PWD/cache/expandir-<X>-<data>.log -- bash $K/expandir-linux.sh --conjunto <X>`. Ele mesmo se recusa a seguir se a NTFS ainda estiver marcada para verificação.
5. **Registrar**: `pkexec bash scripts/linux/inventario-discos.sh`. Entrada no `docs/diario.md`, linha de tamanhos no `docs/02-guia-instalacao.md` (passo 25; no C, também o `docs/01-plano-geral.md`). Apagar o `RETRAIR-<X>.md`. Commit e push (sem pedir).

## Lições (05/12/2026)
- O `ntfsresize` só move a `$Mft` pelo Linux; o Windows não consegue retrair além dela.
- Depois do `ntfsresize`, a NTFS fica marcada para verificação. O Windows nem sempre roda o chkdsk sozinho no boot; `chkdsk X: /f /x` resolve em segundos sem reiniciar (no D: e no E:).
- O `sfdisk --append` avisa que a releitura falhou (disco em uso) e o `partx --add` dá erro: é esperado. O que vale é o kernel ter a partição com o início e o tamanho certos (o script confere).
- Tempos medidos: D: (SSD) 33 min para 119 GB realocados; E: (HDD SMR) 42 min para 128 GB.
- Hibernação ou inicialização rápida ligadas no Windows fazem o `ntfsresize` recusar. Desligar no Windows antes (`powercfg /h off`).
