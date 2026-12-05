#!/bin/bash
# Encolhe o E: (/dev/sda2, HDD WDC) em 150 GiB. Roda como root.
# Iniciar (suspensão/desligamento bloqueados enquanto roda):
#   pkexec systemd-run --unit encolher-e --collect \
#     systemd-inhibit --what=sleep:shutdown:idle --who=encolher-e --why="ntfsresize no E:" \
#     /home/sanderson/git/pc-enhancement/scripts/linux/encolher-ntfs/encolher-e.sh
# Acompanhar: monitor.py (barra de progresso no navegador) ou o log.
set -u
DISCO=/dev/sda; PART=/dev/sda2; N=2
ANTES=3697278976; NOVO=3382706176; ALVO=$((NOVO*512))
LOG=/home/sanderson/git/pc-enhancement/cache/encolher-e-20261205.log
RAW=/home/sanderson/git/pc-enhancement/cache/encolher-e-20261205.progresso   # saída bruta, com o percentual (lida pelo monitor)
BKP=/home/sanderson/git/pc-enhancement/cache/backup-gpt-sda-antes-encolher-e-20261205.sfdisk
umask 022
exec > >(tee -a "$RAW" | stdbuf -o0 tr '\r' '\n' | grep --line-buffered -v 'percent completed' >>"$LOG") 2>&1

echo "== início $(date '+%F %T')"; echo "partição: $PART  disco: $DISCO"
echo "== 0. Conferências"
[ "$(lsblk -dno MODEL $DISCO)" = "WDC WD20EZAZ-00L9GB0" ] || { echo "ERRO: modelo errado"; exit 1; }
[ "$(lsblk -no FSTYPE $PART)" = ntfs ] || { echo "ERRO: não é ntfs"; exit 1; }
[ "$(cat /sys/class/block/sda2/size)" = "$ANTES" ] || { echo "ERRO: tamanho inesperado"; exit 1; }
if findmnt $PART >/dev/null; then umount $PART || { echo "ERRO: não desmontou"; exit 1; }; fi
echo ok

echo "== 1. Backup da tabela de partições"
sfdisk --dump $DISCO > "$BKP" && chown sanderson:sanderson "$BKP" && echo "salvo em $BKP" || { echo "ERRO: backup"; exit 1; }

echo "== 2. ntfsresize (real) para $ALVO bytes  $(date +%T)"
echo y | stdbuf -o0 ntfsresize --size $ALVO $PART; rc=$?
echo "ntfsresize terminou com código $rc  $(date +%T)"
[ $rc -eq 0 ] || { echo "ERRO: ntfsresize falhou; partição NÃO foi reduzida"; exit $rc; }

echo "== 3. Reduzir a partição $N para $NOVO setores"
echo ",$NOVO" | sfdisk -N $N --no-reread $DISCO
partx -u -n $N $DISCO
echo "tamanho da partição agora: $(cat /sys/class/block/sda2/size) setores"

echo "== 4. Conferência final"
ntfsresize --info $PART | grep -E 'Current|Space in use'
sfdisk -l $DISCO | sed -n '/^Dispositivo\|^Device/,$p'
chown sanderson:sanderson "$LOG" "$RAW"
echo "== fim $(date '+%F %T')"
