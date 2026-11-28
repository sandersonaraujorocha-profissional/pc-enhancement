# 04 – Manutenção

## Btrfs (sistema)
- `btrfs scrub` mensal (`btrfs-scrub@-.timer`).
- Manter ≥ 15 GB livres. Medir com `sudo btrfs filesystem usage /`, nunca com `df`.
- Se der "sem espaço" com espaço sobrando: `sudo btrfs balance start -dusage=50 /`.
- O Timeshift cria um snapshot automático antes de cada `pamac upgrade`.

## ext4 (jogos)
- Pode passar de 95% de uso. Manter livre o tamanho da maior atualização esperada.

## Integridade
- Jogos: Steam → Propriedades → Arquivos instalados → Verificar integridade.
- Sistema: `pacman -Qkk`.

## Proibido
- Overclock de qualquer hardware.
