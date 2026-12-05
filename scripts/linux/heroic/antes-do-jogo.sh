#!/bin/bash
# Heroic: script "antes do jogo" (padrão global beforeLaunchScriptPath, herdado por todo jogo novo).
# Deixa no prefixo só C: e as pastas de jogos abaixo; remove as outras letras
# (Z: = todo o sistema; o Wine/Proton também cria X: = pasta pessoal, W: = /mnt, S: = disco do jogo).
# Jogo fora dessas pastas: nada é removido (senão o jogo não abriria) e o log avisa.
# Repete por 2 min em segundo plano: o prefixo é criado depois deste script no primeiro início,
# e o Proton recria as letras a cada início. Log: ~/.local/state/Heroic/logs/antes-do-jogo.log
set -u
declare -A MAPA=([d:]=/mnt/jogos-ssd/Games/PC [e:]=/mnt/jogos-hdd/Games/PC)
LOG=$HOME/.local/state/Heroic/logs/antes-do-jogo.log
mkdir -p "$(dirname "$LOG")"
log() { echo "$(date '+%F %T') [${HEROIC_GAME_TITLE:-?}] $*" | tee -a "$LOG"; }

P=${HEROIC_GAME_PREFIX:-}
[ -n "$P" ] || { log "sem HEROIC_GAME_PREFIX (jogo nativo?): nada a fazer"; exit 0; }
JOGO=$(readlink -f "${HEROIC_GAME_EXEC:-$PWD}")
dentro=0
for alvo in "${MAPA[@]}"; do [[ "$JOGO" == "$alvo"/* ]] && dentro=1; done
if [ "$dentro" = 0 ]; then
  log "AVISO: $JOGO fora de ${MAPA[*]}: letras mantidas (Z: inclusive). Mova o jogo para uma dessas pastas."
  exit 0
fi

aplicar() {
  local dd l
  for dd in "$P/dosdevices" "$P/pfx/dosdevices"; do
    [ -d "$dd" ] || continue
    for l in "${!MAPA[@]}"; do [ -d "${MAPA[$l]}" ] && ln -sfn "${MAPA[$l]}" "$dd/$l"; done
    for l in "$dd"/[a-z]:; do
      [ -L "$l" ] || continue
      case ${l##*/} in c:) ;; *) [ -n "${MAPA[${l##*/}]:-}" ] || rm -f "$l" ;; esac
    done
  done
}
aplicar
log "letras: $(ls "$P/dosdevices" 2>/dev/null | grep -E '^[a-z]:$' | tr '\n' ' ')(prefixo $P)"
( for _ in $(seq 240); do aplicar; sleep 0.5; done
  log "após 2 min: $(ls "$P/dosdevices" 2>/dev/null | grep -E '^[a-z]:$' | tr '\n' ' ')" ) </dev/null >/dev/null 2>&1 &
disown
exit 0
