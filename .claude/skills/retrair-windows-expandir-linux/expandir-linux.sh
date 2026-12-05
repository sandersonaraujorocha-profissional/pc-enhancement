#!/bin/bash
# Dá a lacuna logo depois da NTFS ao destino Linux do conjunto. Roda como root.
# Uso: expandir-linux.sh --conjunto E|D|C [--conferir]
#   --conferir: só mostra a lacuna e o que seria feito (pode rodar sem root).
set -euo pipefail
source "$(dirname "$(readlink -f "$0")")/conjuntos.sh"
CONF=0
while [ $# -gt 0 ]; do case $1 in
  --conjunto) C=$2; shift 2 ;; --conferir) CONF=1; shift ;;
  *) echo "opção desconhecida: $1"; exit 2 ;; esac; done
conjunto "${C:-}"
lacuna
echo "conjunto $CONJ → $NOME_DESTINO; disco $DISCO (serial $SERIAL)"
if [ "$LAC_TAM" -lt 2097152 ]; then echo "sem lacuna de pelo menos 1 GiB depois de $PART: nada a fazer"; exit 3; fi
if [ "$DESTINO" = lvm ]; then
  TIPO=E6D6D379-F507-44C2-A23C-238F2A3DF928
  NOME=$VG-$(( $(lsblk -nlo FSTYPE "$DISCO" | grep -c LVM2_member) + 1 ))
else
  TIPO=0FC63DAF-8483-4772-8E79-3D69D8477DE4
  NOME=sistema-$(( $(lsblk -nlo FSTYPE "$DISCO" | grep -c btrfs) + 1 ))
fi
echo "lacuna: início $LAC_INI, $LAC_TAM setores ($((LAC_TAM / 2097152)) GiB) → partição \"$NOME\" ($DESTINO)"
[ "$CONF" = 1 ] && exit 0

if [ "$CONJ" != C ] && findmnt "$PART" >/dev/null; then umount "$PART"; fi
ntfsresize --info "$PART" >/dev/null || { echo "ERRO: NTFS ainda marcado para verificação; validar no Windows primeiro"; exit 1; }

BKP=$CACHE/backup-gpt-$D-antes-expandir-$CONJ-$HOJE.sfdisk
sfdisk --dump "$DISCO" >"$BKP"; chown --reference="$CACHE" "$BKP"; echo "backup da GPT: $BKP"
echo "start=$LAC_INI, size=$LAC_TAM, type=$TIPO, name=$NOME" | sfdisk --append --no-reread "$DISCO" || true
partx --add "$DISCO" 2>/dev/null || true   # costuma dar erro com o disco em uso; o que vale é a conferência abaixo
udevadm settle
NOVA=
for p in /sys/block/$D/$D*; do
  [ "$(cat "$p/start")" = "$LAC_INI" ] && [ "$(cat "$p/size")" = "$LAC_TAM" ] && NOVA=/dev/$(basename "$p")
done
[ -n "$NOVA" ] || { echo "ERRO: o kernel não registrou a nova partição; parar e reportar"; exit 1; }
echo "nova partição: $NOVA"

if [ "$DESTINO" = lvm ]; then
  pvcreate "$NOVA"
  vgextend "$VG" "$NOVA"
  lvextend -r -l +100%FREE "/dev/$VG/jogos"
  df -h "/dev/$VG/jogos"
else
  btrfs device add "$NOVA" /
  btrfs filesystem usage -g /
fi
mount -a || true
lsblk "$DISCO"
echo "== expansão concluída"
