#!/bin/bash
# Retrai a NTFS de um conjunto em N GiB (ntfsresize + sfdisk). Roda como root.
# Uso: retrair-ntfs.sh --conjunto E|D|C --gib N [--simular]
#   --simular: só leitura (ntfsresize --info e --no-action); remonta a NTFS no fim.
set -u
source "$(dirname "$(readlink -f "$0")")/conjuntos.sh"
SIM=0; GIB=
while [ $# -gt 0 ]; do case $1 in
  --conjunto) C=$2; shift 2 ;; --gib) GIB=$2; shift 2 ;; --simular) SIM=1; shift ;;
  *) echo "opção desconhecida: $1"; exit 2 ;; esac; done
[[ "${GIB:-}" =~ ^[0-9]+$ && $GIB -gt 0 ]] || { echo "ERRO: --gib N obrigatório"; exit 2; }
conjunto "${C:-}"
command -v ntfsresize >/dev/null || { echo "ERRO: instale ntfsprogs"; exit 1; }

ATUAL=$(cat /sys/block/$D/$D$NPART/size)
NOVO=$(( ATUAL - GIB * 2097152 )); ALVO=$(( NOVO * 512 ))
echo "== 0. Conferências  conjunto $CONJ → $NOME_DESTINO"
echo "disco $DISCO (serial $SERIAL)  partição $PART: $ATUAL → $NOVO setores (−$GIB GiB, alvo $ALVO bytes)"
[ "$NOVO" -gt 0 ] || { echo "ERRO: tamanho pedido maior que a partição"; exit 1; }
if findmnt "$PART" >/dev/null; then umount "$PART" || { echo "ERRO: não desmontou $PART"; exit 1; }; fi

echo "== 1. Simulação"
ntfsresize --info "$PART" || { echo "ERRO: ntfsresize --info recusou (NTFS sujo/hibernado? validar no Windows)"; exit 1; }
ntfsresize --no-action --size "$ALVO" "$PART" || { echo "ERRO: simulação falhou; nada foi alterado"; exit 1; }
if [ "$SIM" = 1 ]; then
  [ "$CONJ" != C ] && mount "$MONT_NTFS" 2>/dev/null
  echo "== simulação ok (nada alterado)"; exit 0
fi

echo "== 2. Backup da tabela de partições"
BKP=$CACHE/backup-gpt-$D-antes-retrair-$CONJ-$HOJE.sfdisk
sfdisk --dump "$DISCO" >"$BKP" && chown --reference="$CACHE" "$BKP" && echo "salvo em $BKP" || { echo "ERRO: backup"; exit 1; }

echo "== 3. ntfsresize (real) $(date +%T)"
echo y | stdbuf -o0 ntfsresize --size "$ALVO" "$PART"; rc=$?
echo "ntfsresize terminou com código $rc $(date +%T)"
[ $rc -eq 0 ] || { echo "ERRO: ntfsresize falhou; partição NÃO foi reduzida"; exit $rc; }

echo "== 4. Reduzir a partição $NPART para $NOVO setores"
echo ",$NOVO" | sfdisk -N "$NPART" --no-reread "$DISCO"
partx -u -n "$NPART" "$DISCO"
[ "$(cat /sys/block/$D/$D$NPART/size)" = "$NOVO" ] || { echo "ERRO: kernel não vê o tamanho novo"; exit 1; }
lacuna
echo "partição agora $NOVO setores; lacuna livre: início $LAC_INI, $((LAC_TAM / 2097152)) GiB"
echo "== retração concluída: validar no Windows antes de expandir (a NTFS fica desmontada)"
