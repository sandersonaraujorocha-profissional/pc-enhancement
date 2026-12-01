# 04 – Manutenção

## Btrfs (sistema)
- `btrfs scrub` mensal (`btrfs-scrub@-.timer`).
- Manter ≥ 15 GB livres. Medir com `sudo btrfs filesystem usage /`, nunca com `df`.
- Se der "sem espaço" com espaço sobrando: `sudo btrfs balance start -dusage=50 /`.
- O Timeshift cria um snapshot automático antes de cada `pamac upgrade`.

## Boot
- `/boot` é ext4 separado (sdb7). Ele não entra nos snapshots do Timeshift: ver [guia, passo 23](02-guia-instalacao.md#pós-instalação).
- A cada atualização do pacote `grub`, o hook `98-install-grub` roda o `grub-install` sozinho. Hoje ele termina com "efibootmgr falhou ao registar a entrada" porque o Linux não acessa as variáveis EFI (pendência 26). É esperado: os arquivos do GRUB são atualizados e o `update-grub` roda em seguida. Conferir que a saída mostra "Encontrado Windows Boot Manager".
- Se o Manjaro sumir do boot: **F11 → Windows Boot Manager** e corrigir a entrada pelo `bcdedit` no Windows (backups da BCD em `C:\Users\ghost\bcd-backup`).

## ext4 (jogos)
- Pode passar de 95% de uso. Manter livre o tamanho da maior atualização esperada.

## Integridade
- Jogos: Steam → Propriedades → Arquivos instalados → Verificar integridade.
- Sistema: `pacman -Qkk`.

## Proibido
- Overclock de qualquer hardware.
