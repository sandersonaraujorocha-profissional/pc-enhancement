#!/bin/bash
# Roda um comando gravando a saída (stdout+stderr, crua) num log com marcadores de início e fim.
# Uso: executar.sh LOG -- comando [args...]
# Não imprime a saída (economiza tokens): só a linha de fim. Ler o resultado com resumo.sh.
# O log é recriado a cada execução. Funciona como root (pkexec/systemd-run): o log fica com o dono da skill.
set -u
LOG=$1; shift; [ "${1:-}" = "--" ] && shift
mkdir -p "$(dirname "$LOG")"
DONO=$(stat -c %U "$(dirname "$(readlink -f "$0")")")
echo "== início $(date '+%F %T')  $*" >"$LOG"
[ "$(id -u)" = 0 ] && chown "$DONO": "$LOG"
stdbuf -o0 -e0 "$@" >>"$LOG" 2>&1
rc=$?
echo "== fim rc=$rc $(date '+%F %T')" | tee -a "$LOG"
exit "$rc"
