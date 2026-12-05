#!/bin/bash
# Heroic: script "antes do jogo" (padrão global beforeLaunchScriptPath).
# Aplica as regras de letras de unidade (letras.py) no prefixo do jogo antes de ele iniciar.
# O vigia heroic-letras faz o mesmo continuamente; este script cobre o instante antes do início.
[ -n "${HEROIC_GAME_PREFIX:-}" ] || exit 0
exec /usr/bin/python3 -I "$(dirname "$(readlink -f "$0")")/letras.py" --prefixo "$HEROIC_GAME_PREFIX" --exe "${HEROIC_GAME_EXEC:-$PWD}"
