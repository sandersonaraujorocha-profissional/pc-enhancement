# 02 – Guia de instalação

Pré-requisito: o portão da [lista de pendências](pendencias.md) liberado.

## Windows
1. [X] C: com ≥ 90 GB livres.
2. [X] `powercfg /h off` (admin). Desliga a hibernação e a Inicialização Rápida.
3. [X] Liberar o fim do C:: pagefile movido temporariamente para o D:, ponto de restauração apagado (a Restauração continua ligada) e diário USN recriado.
4. [X] Limite final: `$Mft` (o Windows não a move). Máximo de 55 GB.
5. [X] C: encolhido no máximo (`Resize-Partition` até `SizeMin`): **55 GB não alocados** entre o C: e o Recovery.
6. [X] Ponto de restauração "Antes do dual boot Manjaro" criado e pagefile devolvido ao C: (gerenciado pelo Windows).
7. [X] Gravar o pendrive do Manjaro GNOME (ISO conferida, Rufus em modo DD).

## BIOS
8. [X] Secure Boot já desativado (pendência 4).
9. [X] Dar boot pelo pendrive (UEFI).

## Instalação (Calamares)
> **Feito em 2026-12-01, com desvios** (detalhes no [diário](diario.md)):
> - Além da btrfs, foi criado um **`/boot` ext4 de 1 GiB** depois dela: com `/boot` no btrfs o GRUB dava "premature end of file" no `vmlinuz`. Sobraram ~3 GiB livres antes do Recovery.
> - O instalador falhou na etapa do carregador de boot (erro 1). Causa provável: o firmware não expõe as variáveis EFI ao Linux (ver pendência 26), então o `efibootmgr` falha. Concluído por chroot: `grub-install --no-nvram`, `mkinitcpio -P`, `update-grub`.
> - Por ter parado no carregador de boot, as etapas seguintes não rodaram: o **LibreOffice** marcado no passo 16 não foi instalado.
> - A entrada "Manjaro" da placa foi criada e depois reapontada pelo Windows (`bcdedit`), não pela BIOS.

No live, abra **"Install Manjaro Linux"** na tela de boas-vindas.

10. [X] Telas iniciais:
    - Idioma: Português (Brasil)
    - Local: America/Sao_Paulo
    - Teclado: Portuguese (Brazil), ABNT2
11. [X] Partições → **Particionamento manual** → Dispositivo de armazenamento: **KINGSTON SA400S37480G (~447 GiB)**.
    ⚠️ **Nunca** clicar em "Nova tabela de partições". Não mexer em nenhuma partição existente, exceto a EFI no passo 13.
12. [X] Selecionar o **Espaço livre (~55 GiB)** entre o NTFS de ~391 GiB e o Recovery de ~1 GiB → **Criar**:
    - Tamanho: **51200 MiB** (50 GiB)
    - Sistema de arquivos: **btrfs**
    - Ponto de montagem: **/**
    - Sem criptografia
13. [X] ⚠️ O instalador recusa a EFI de 100 MiB (exige ~300 MiB). Solução usada: criar uma **EFI nova de 1 GiB** (FAT32, flag `boot`/`esp`, `/boot/efi`) no início do espaço livre, antes da btrfs. A EFI do Windows não foi tocada.
14. [X] Conferir a tabela. Deve haver só **duas** alterações: a nova btrfs de 50 GiB em `/` e a EFI montada em `/boot/efi`. Os ~5 GiB restantes continuam como espaço livre. Nada nos outros dois discos.
    - Se aparecer um aviso sobre swap, ignorar (usaremos zram).
15. [X] Usuário: nome, nome do computador, senha. Marcar "usar a mesma senha para a conta de administrador".
16. [X] Office: o plano era **sem suíte de escritório**; na prática foi marcado o LibreOffice, que não chegou a ser instalado (ver o quadro acima).
17. [X] Resumo: conferir de novo que só aparecem as duas operações do passo 14 → **Instalar**.
18. [X] Ao terminar: reiniciar e **tirar o pendrive** quando a tela apagar.
19. [X] Se o PC entrar direto no Windows: na BIOS, colocar **manjaro** acima de "Windows Boot Manager" na ordem de boot.
20. [X] Conferir que o GRUB lista o Manjaro e o Windows e que os dois iniciam. Se o Windows não aparecer, corrigimos no pós-instalação (`os-prober`).

## Pós-instalação
21. [X] Relógio: o Windows já está em UTC (pendência 10). No Linux, manter o padrão (`timedatectl` deve mostrar `RTC in local TZ: no`). Conferido em 2026-12-01.
22. [X] Ajustar os subvolumes, a montagem e o swap. O instalador já criou `@`, `@home`, `@cache` e `@log`, com `compress=zstd:1`.
    - [X] `@docker` criado e montado em `/var/lib/docker`; `noatime` em todas as linhas btrfs; `/boot/efi` passou para depois de `/boot` no fstab (o instalador gravou na ordem inversa e o `findmnt --verify` acusava erro). Backup: `/etc/fstab.bak-20261201`. Feito em 2026-12-02.
    - [X] zram: `zram-generator` com `/etc/systemd/zram-generator.conf` (metade da RAM, máx. 8 GB, zstd, prioridade 100) → `/dev/zram0` de 7,5 GB. Ajustes da ArchWiki em `/etc/sysctl.d/99-vm-zram-parameters.conf` (`swappiness` 180, `page-cluster` 0). Feito em 2026-12-02.
23. [X] Timeshift em modo Btrfs, só `@`, com `timeshift-autosnap-manjaro` e `grub-btrfs`. Feito em 2026-12-02.
    - **Retenção:** autosnap antes de cada atualização (até 3, no máximo 1 a cada 18 h) + 2 semanais. Sem diários e sem snapshot no boot. O agendamento usa o `cronie` (habilitado). Backup da configuração original: `/etc/timeshift/timeshift.json.bak-20261202`.
    - **Efeito do `/boot` separado:** o `/boot` (ext4) não entra nos snapshots, mas os módulos do kernel (`/usr/lib/modules`) estão no `@`. Sem cuidado, restaurar um snapshot anterior a uma troca de kernel deixaria o kernel do `/boot` sem os módulos correspondentes.
    - **Mitigação:** o hook `/etc/pacman.d/hooks/00-bootbackup.hook` roda `/usr/local/bin/bootbackup` antes do autosnap, em toda atualização. Ele copia o `/boot` para `/.bootbackup` (dentro do `@`) com `rsync`, só o que mudou, e anuncia na saída do pacman: "Backup do /boot para /.bootbackup…" seguido de "/boot sem mudanças" ou "N arquivo(s) atualizado(s) em X s". Medido: 1,0 s na primeira cópia (405 arquivos), 0,1 s depois.
    - **Restaurar um snapshot:** ver [manutenção](04-manutencao.md#timeshift).
    - Snapshot base: `2026-12-02_06-18-43` (kernel 7.3, VS Code). O snapshot automático de 01/12 (kernel 7.1, ~7 GiB exclusivos) foi apagado.
24. [X] Drivers NVIDIA via `mhwd`: `video-nvidia` instalado pelo instalador (driver aberto 620, `linux73-nvidia-open`), em uso na GTX 1650. Conferido em 2026-12-01.
25. [X] Criar o `vg-hdd` nos 100 GB do HDD:
    ```
    pvcreate /dev/sdX3
    vgcreate vg-hdd /dev/sdX3
    lvcreate -l 100%FREE -n jogos vg-hdd
    mkfs.ext4 -m 1 /dev/vg-hdd/jogos
    ```
    Montar em `/mnt/jogos-hdd` (fstab por UUID).
    Repetir para o `vg-ssd` nos 65 GB do SSD 960, montado em `/mnt/jogos-ssd`.
    - Feito em 2026-12-02 (via `pkexec`): partição 3 "Linux LVM" acrescentada no espaço livre do fim de cada disco (MSR e NTFS intactos), identificando os discos pelo número de série. `vg-hdd/jogos` 100 GiB e `vg-ssd/jogos` 65 GiB, ext4 `-m 1`, rótulos `jogos-hdd` e `jogos-ssd`.
    - Expandidos em 2026-12-05 com 150 GiB tirados de D: e E: (ver diário): `vg-ssd/jogos` 215 GiB (`sdc3` + `sdc4`) e `vg-hdd/jogos` 250 GiB (`sda3` + `sda4`).
    - fstab: `defaults,noatime,nofail,x-gvfs-show` (aparecem como **Jogos HDD** e **Jogos SSD** no Arquivos). Pastas com o usuário como dono.
    - Backups das tabelas de partição (antes da mudança): `cache/backup-gpt-sda-…-20261202.sfdisk` e `cache/backup-gpt-sdc-…-20261202.sfdisk`. Backup do fstab: `/etc/fstab.bak-20261202`.
26. [X] Montar D: e E: via `ntfs3` (fstab por UUID), **somente leitura** (`ro`), visíveis no Arquivos. C: também `ro`, sob demanda (`noauto`). Decisão de 2026-12-02: o Linux nunca escreve no NTFS; os jogos são copiados para os volumes Linux conforme forem validados.
    - Feito em 2026-12-02: `/mnt/win-d` e `/mnt/win-e` (montam no boot) e `/mnt/win-c` (sob demanda), opções `ro,noatime,nofail,uid,gid,umask=022,x-gvfs-show`. Aparecem no Arquivos como Windows C/D/E, sempre só leitura. Backup do fstab: `/etc/fstab.bak-20261202-ntfs`.
27. [X] Steam com bibliotecas em `/mnt/jogos-ssd/SteamLibrary` e `/mnt/jogos-hdd/SteamLibrary`, Proton Experimental como padrão. Feito em 2026-12-02. Os jogos da Steam **não** são migrados do Windows: são baixados de novo no Linux. Outros arquivos (emuladores, saves, documentos) o dono copia manualmente do NTFS com o tempo. Primeiro teste com Proton: Alice: Madness Returns.
28. [ ] Softwares do [doc 05](05-softwares.md).

## Facultativo: saves dos emuladores
29. [ ] No Windows: localizar os emuladores instalados e as pastas de save/progresso de cada um.
30. [ ] Rodar `scripts/windows/backup-saves-emuladores.ps1`. Ele gera um pacote por emulador (zip + `MAPA.md` com o destino no Linux) em `backup/`, que fica fora do Git.
31. [ ] No Linux: restaurar cada pacote no emulador correspondente e conferir se o progresso abre.
