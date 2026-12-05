#!/bin/bash
# Heroic: script "antes do jogo" (padrão global beforeLaunchScriptPath, herdado por todo jogo novo).
# Remove a unidade Z: (todo o sistema de arquivos) do prefixo e mapeia só as pastas de jogos do Heroic:
#   D: → /mnt/jogos-ssd/Heroic/Jogos    E: → /mnt/jogos-hdd/Heroic/Jogos
# Jogo fora dessas pastas: o Z: fica (senão o jogo não abriria) e o log do Heroic avisa.
# Roda de novo em segundo plano por 2 min, porque o prefixo é criado no primeiro início e o
# Wine/Proton pode recriar o Z: ao atualizar o prefixo.
set -u
declare -A MAPA=([d:]=/mnt/jogos-ssd/Heroic/Jogos [e:]=/mnt/jogos-hdd/Heroic/Jogos)
P=${HEROIC_GAME_PREFIX:-}
[ -n "$P" ] || { echo "[antes-do-jogo] sem HEROIC_GAME_PREFIX (jogo nativo?): nada a fazer"; exit 0; }

JOGO=$(readlink -f "${HEROIC_GAME_EXEC:-$PWD}")
dentro=0
for alvo in "${MAPA[@]}"; do [[ "$JOGO" == "$alvo"/* ]] && dentro=1; done
if [ "$dentro" = 0 ]; then
  echo "[antes-do-jogo] AVISO: $JOGO fora de ${MAPA[*]}: Z: mantido. Mova o jogo para uma dessas pastas."
  exit 0
fi

aplicar() {
  local dd
  for dd in "$P/pfx/dosdevices" "$P/dosdevices"; do
    [ -d "$dd" ] || continue
    for l in "${!MAPA[@]}"; do [ -d "${MAPA[$l]}" ] && ln -sfn "${MAPA[$l]}" "$dd/$l"; done
    rm -f "$dd/z:"
  done
}
aplicar
echo "[antes-do-jogo] Z: removido e D:/E: mapeados em $P"
( for _ in $(seq 240); do aplicar; sleep 0.5; done ) </dev/null >/dev/null 2>&1 &
disown
exit 0
