#!/usr/bin/env bash
# Gera docs/inventario-discos.md com o layout atual dos discos (somente leitura).
# Uso: sudo ./scripts/linux/inventario-discos.sh
set -euo pipefail

raiz="$(cd "$(dirname "$0")/../.." && pwd)"
saida="$raiz/docs/inventario-discos.md"

{
  echo "# Inventário de discos"
  echo
  echo "Gerado em $(date '+%Y-%m-%d %H:%M') no Linux por \`scripts/linux/inventario-discos.sh\`."
  echo
  echo "## Discos e partições"
  echo '```'
  lsblk -o NAME,SIZE,TYPE,FSTYPE,LABEL,MOUNTPOINTS,MODEL
  echo '```'
  echo
  echo "## Espaço livre por disco"
  echo '```'
  for d in $(lsblk -dno NAME,TYPE | awk '$2=="disk"{print $1}'); do
    echo "/dev/$d"; parted -s "/dev/$d" unit GB print free 2>/dev/null | grep -i 'free' || true
  done
  echo '```'
  if command -v btrfs >/dev/null && findmnt -t btrfs / >/dev/null; then
    echo
    echo "## Btrfs (sistema)"
    echo '```'
    btrfs filesystem show /
    btrfs filesystem usage -g /
    echo '```'
  fi
  if command -v vgs >/dev/null; then
    echo
    echo "## LVM (jogos)"
    echo '```'
    pvs; echo; vgs; echo; lvs
    echo '```'
  fi
  echo
  echo "## Uso"
  echo '```'
  df -hT -x tmpfs -x devtmpfs -x efivarfs
  echo '```'
} > "$saida"

echo "Inventário salvo em $saida"
