# 01 – Plano geral

## Discos
| Disco | Tipo | Layout | Papel |
|---|---|---|---|
| Kingston 480 GB | SSD | EFI 100 MB · MSR · C: · EFI 1 GB · btrfs 50 GB · /boot 1 GB · ~3 GB livres · Recovery 1 GB | Sistema (Windows → Linux) |
| Kingston 960 GB | SSD | MSR · D: 829 GB · 65 GB não alocados (futuro `vg-ssd`) | Jogos |
| WD 2 TB | HDD | MSR · E: 1.763 GB · 100 GB não alocados (futuro `vg-hdd`) | Jogos e dados |

## Sistema: Btrfs no SSD 480 GB
- Layout atual (2026-12-01):
  | Partição | Tamanho | FS | Uso |
  |---|---|---|---|
  | sdb1 | 100 MB | vfat | EFI do Windows (não mexer) |
  | sdb2 | 16 MB | — | MSR |
  | sdb3 | 391 GB | NTFS | C: |
  | sdb5 | 1 GB | vfat | EFI do Linux (`/boot/efi`, GRUB em `\EFI\Manjaro`) |
  | sdb6 | 50 GB | btrfs | `/` (pool do sistema) |
  | sdb7 | 1 GB | ext4 | `/boot` (kernels e initramfs) |
  | — | ~3 GB | livre | folga para o Recovery crescer |
  | sdb4 | 1 GB | NTFS | Recovery |

  As letras `sdX` podem mudar entre boots; o fstab usa UUID.
- Layout alvo:
  ```
  [EFI][MSR][ C: encolhendo ][Linux-N]…[Linux-2][EFI 1G][Linux-1 50G][/boot 1G][~3G livre][Recovery]
                             └────────────── pool Btrfs ──────────────┘
  ```
  Cada rodada cria uma partição nova logo depois do C: (antes da EFI de 1 GB). O Btrfs aceita dispositivos não contíguos.
- Subvolumes: `@` (snapshots do Timeshift), `@home`, `@log`, `@cache`, `@docker` (`/var/lib/docker`). Só o `@` entra nos snapshots.
- `/boot` separado em ext4 (desde a reinstalação de 01/12, porque o GRUB não lia o kernel no btrfs). Consequência: o kernel e o initramfs **não** entram nos snapshots do Timeshift. Ver [guia, passo 23](02-guia-instalacao.md#pós-instalação).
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
