# 01 – Plano geral

## Discos
| Disco | Tipo | Layout | Papel |
|---|---|---|---|
| Kingston 480 GB | SSD | EFI 100 MB · MSR · C: · Recovery 1 GB | Sistema (Windows → Linux) |
| Kingston 960 GB | SSD | MSR · D: (98% cheio) | Jogos |
| WD 2 TB | HDD | MSR · E: (97% cheio) · 63 GB não alocados | Jogos e dados |

## Sistema: Btrfs no SSD 480 GB
- Layout alvo:
  ```
  [EFI][MSR][ C: encolhendo ][Linux-N]…[Linux-2][Linux-1 50G][~5G livre][Recovery]
                             └──────────── pool Btrfs ──────────────┘
  ```
- Subvolumes: `@` (snapshots do Timeshift), `@home`, `@log`, `@cache`, `@docker` (`/var/lib/docker`). Só o `@` entra nos snapshots.
- Montagem: `compress=zstd:1,noatime`.
- Swap: zram.

## Jogos: LVM + ext4
- Um VG por disco: `vg-hdd` (HDD) e `vg-ssd` (SSD 960 GB).
- Formatação: `mkfs.ext4 -m 1`.

## Como o Linux cresce
Ao encolher, o NTFS libera espaço no fim da partição. Esse espaço vira **uma partição nova adicionada ao pool**, e nenhum dado é movido. Ver [03-ciclo-de-expansao](03-ciclo-de-expansao.md).

## Regras
1. Um pool por disco físico.
2. Jogos podem rodar do NTFS. **Qualquer operação com risco de corromper uma partição NTFS só acontece com autorização explícita.** Exemplos: montar com escrita com o Windows hibernado ou com Inicialização Rápida, `ntfsfix`, reparos a partir do Linux, mexer em partições.
3. Proibido overclock de qualquer hardware.
4. Downloads nunca é apagado.
5. Ações destrutivas só com "ok" explícito.
