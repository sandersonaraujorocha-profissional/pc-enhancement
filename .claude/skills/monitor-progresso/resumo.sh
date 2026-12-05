#!/bin/bash
# Últimas linhas de um log, sem as linhas de progresso (\r e percentuais). Uso: resumo.sh LOG [N=20]
tr '\r' '\n' <"$1" | grep -Ev '^\s*$|^\s*[0-9]{1,3}([.,][0-9]+)?\s*(%|percent)' | grep -Ev '[0-9]{1,3}([.,][0-9]+)? ?(%|percent( completed)?)\s*$' | tail -n "${2:-20}"
