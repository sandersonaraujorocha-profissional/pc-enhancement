# 04 – Manutenção

## Btrfs (sistema)
- `btrfs scrub` mensal (`btrfs-scrub@-.timer`).
- Manter ≥ 15 GB livres. Medir com `sudo btrfs filesystem usage /`, nunca com `df`.
- Se der "sem espaço" com espaço sobrando: `sudo btrfs balance start -dusage=50 /`.

## Timeshift
- Snapshots só do `@` (sistema). `/home`, logs, cache, Docker e jogos ficam fora: restaurar não apaga nem volta configurações pessoais.
- Automáticos: antes de cada atualização (até 3, no máximo 1 a cada 18 h) e semanais (2). Listar: `sudo timeshift --list`.
- Cada atualização grande pode deixar vários GB presos no snapshot. Se a raiz passar de 35 GB usados, apagar os snapshots mais antigos.
- **Restaurar** (pelo Timeshift ou iniciando o snapshot pelo menu "Manjaro snapshots" do GRUB):
  1. `sudo timeshift --restore` e escolher o snapshot. Reiniciar.
  2. Se o kernel mudou desde o snapshot: `sudo rsync -aHAX --delete --exclude=/efi --exclude=/lost+found /.bootbackup/ /boot/` e `sudo update-grub`. Reiniciar.
  - Ao iniciar um snapshot pelo menu do GRUB, ele usa o kernel atual do `/boot`. Se for de antes de uma troca de kernel, pode falhar: use o Timeshift.

## Pacotes do AUR
- Instalados: `google-chrome` e `visual-studio-code-bin`. Listar: `pacman -Qm`.
- O `pacman -Syu` não os atualiza. O AUR está ligado no pamac (desde 2026-12-03): a loja avisa e atualiza junto com o sistema. Ao atualizar um pacote do AUR, vale olhar o que mudou no PKGBUILD.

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
