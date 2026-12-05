# Tabela dos conjuntos (lida pelos scripts com `source`). Discos identificados pelo serial.
# Uso: conjunto E|D|C  → define SERIAL NPART DESTINO VG MONT_NTFS NOME_DESTINO e DISCO/PART (resolvidos agora)
REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)
CACHE=$REPO/cache
HOJE=$(date +%Y%m%d)
conjunto() {
  case ${1:-} in
    E) SERIAL=WD-WXM2AA0DJSKK;  NPART=2; DESTINO=lvm;   VG=vg-hdd; MONT_NTFS=/mnt/win-e; NOME_DESTINO="Jogos HDD (/mnt/jogos-hdd)" ;;
    D) SERIAL=50026B778530A57D; NPART=2; DESTINO=lvm;   VG=vg-ssd; MONT_NTFS=/mnt/win-d; NOME_DESTINO="Jogos SSD (/mnt/jogos-ssd)" ;;
    C) SERIAL=50026B76830FFA08; NPART=3; DESTINO=btrfs; VG=;       MONT_NTFS=/mnt/win-c; NOME_DESTINO="sanderson-gaming-pc (btrfs /)" ;;
    *) echo "ERRO: conjunto deve ser E, D ou C"; exit 2 ;;
  esac
  CONJ=$1
  DISCO=$(lsblk -dnpo NAME,SERIAL | awk -v s="$SERIAL" '$2==s{print $1}')
  [ -n "$DISCO" ] || { echo "ERRO: disco com serial $SERIAL não encontrado"; exit 1; }
  D=$(basename "$DISCO"); PART=$DISCO$NPART
  [ "$(lsblk -no FSTYPE "$PART")" = ntfs ] || { echo "ERRO: $PART não é ntfs"; exit 1; }
}
# Lacuna logo depois da NTFS: até a próxima partição pela posição no disco (não pelo número).
lacuna() {
  local fim_ntfs prox=0 s p
  fim_ntfs=$(( $(cat /sys/block/$D/$D$NPART/start) + $(cat /sys/block/$D/$D$NPART/size) ))
  for p in /sys/block/$D/$D*; do
    s=$(cat "$p/start"); [ "$s" -ge "$fim_ntfs" ] && { [ "$prox" = 0 ] || [ "$s" -lt "$prox" ]; } && prox=$s
  done
  [ "$prox" = 0 ] && prox=$(( $(cat /sys/block/$D/size) - 34 ))   # fim do disco (GPT reserva)
  LAC_INI=$(( (fim_ntfs + 2047) / 2048 * 2048 ))                   # alinhado a 1 MiB
  LAC_TAM=$(( (prox - LAC_INI) / 2048 * 2048 ))
  [ "$LAC_TAM" -gt 0 ] || LAC_TAM=0
}
