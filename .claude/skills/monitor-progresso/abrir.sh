#!/bin/bash
# Sobe o monitor de um log (como usuário, em segundo plano) e abre no navegador integrado do VS Code.
# Uso: abrir.sh LOG [--intervalo MS] [--porta N] [--pct REGEX]
set -eu
D=$(dirname "$(readlink -f "$0")")
LOG=$(readlink -f "$1"); shift
MS=""; PORTA=""; EXTRA=()
while [ $# -gt 0 ]; do
  case $1 in
    --intervalo) MS=$2; shift 2 ;;
    --porta) PORTA=$2; shift 2 ;;
    --pct) EXTRA+=(--pct "$2"); shift 2 ;;
    *) echo "opção desconhecida: $1" >&2; exit 2 ;;
  esac
done
if [ -z "$PORTA" ]; then
  PORTA=8765
  while ss -Hltn "sport = :$PORTA" | grep -q .; do PORTA=$((PORTA + 1)); done
fi
UNIT=monitor-$(basename "$LOG" .log | tr -c 'a-zA-Z0-9-\n' '-')-$PORTA
systemd-run --user --collect --quiet --unit "$UNIT" \
  python3 -I "$D/monitor.py" "$LOG" --porta "$PORTA" ${MS:+--intervalo "$MS"} "${EXTRA[@]}"
for _ in $(seq 30); do curl -sf -o /dev/null "http://127.0.0.1:$PORTA/status" && break; sleep 0.1; done
URL="http://127.0.0.1:$PORTA/${MS:+?ms=$MS}"
if ls -d ~/.vscode/extensions/sanderson.navegador-integrado-* >/dev/null 2>&1; then
  code --open-url "vscode://sanderson.navegador-integrado/abrir?$URL" >/dev/null 2>&1 &
  echo "Monitor: $URL (navegador integrado do VS Code; unidade $UNIT)"
else
  xdg-open "$URL" >/dev/null 2>&1 &
  echo "Monitor: $URL (extensão navegador-integrado ausente: aberto no navegador padrão; instale pelo SKILL.md)"
fi
