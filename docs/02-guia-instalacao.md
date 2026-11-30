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
9. [ ] Dar boot pelo pendrive (UEFI).

## Instalação (Calamares)
No live, abra **"Install Manjaro Linux"** na tela de boas-vindas.

10. [ ] Telas iniciais:
    - Idioma: Português (Brasil)
    - Local: America/Sao_Paulo
    - Teclado: Portuguese (Brazil), ABNT2
11. [ ] Partições → **Particionamento manual** → Dispositivo de armazenamento: **KINGSTON SA400S37480G (~447 GiB)**.
    ⚠️ **Nunca** clicar em "Nova tabela de partições". Não mexer em nenhuma partição existente, exceto a EFI no passo 13.
12. [ ] Selecionar o **Espaço livre (~55 GiB)** entre o NTFS de ~391 GiB e o Recovery de ~1 GiB → **Criar**:
    - Tamanho: **51200 MiB** (50 GiB)
    - Sistema de arquivos: **btrfs**
    - Ponto de montagem: **/**
    - Sem criptografia
13. [X] ⚠️ O instalador recusa a EFI de 100 MiB (exige ~300 MiB). Solução usada: criar uma **EFI nova de 1 GiB** (FAT32, flag `boot`/`esp`, `/boot/efi`) no início do espaço livre, antes da btrfs. A EFI do Windows não foi tocada.
    ~~Selecionar a partição FAT32 de 100 MiB → Editar:~~
    - Conteúdo: **Manter** (não formatar)
    - Ponto de montagem: **/boot/efi**
14. [ ] Conferir a tabela. Deve haver só **duas** alterações: a nova btrfs de 50 GiB em `/` e a EFI montada em `/boot/efi`. Os ~5 GiB restantes continuam como espaço livre. Nada nos outros dois discos.
    - Se aparecer um aviso sobre swap, ignorar (usaremos zram).
15. [ ] Usuário: nome, nome do computador, senha. Marcar "usar a mesma senha para a conta de administrador".
16. [ ] Office: **Sem suíte de escritório**.
17. [ ] Resumo: conferir de novo que só aparecem as duas operações do passo 14 → **Instalar**.
18. [ ] Ao terminar: reiniciar e **tirar o pendrive** quando a tela apagar.
19. [ ] Se o PC entrar direto no Windows: na BIOS, colocar **manjaro** acima de "Windows Boot Manager" na ordem de boot.
20. [ ] Conferir que o GRUB lista o Manjaro e o Windows e que os dois iniciam. Se o Windows não aparecer, corrigimos no pós-instalação (`os-prober`).

## Pós-instalação
21. [ ] Relógio: o Windows já está em UTC (pendência 10). No Linux, manter o padrão (`timedatectl` deve mostrar `RTC in local TZ: no`).
22. [ ] Ajustar os subvolumes (`@log`, `@cache`, `@docker`) e as opções de montagem.
23. [ ] Timeshift em modo Btrfs, só `@`, mais `timeshift-autosnap-manjaro`.
24. [ ] Drivers NVIDIA via `mhwd`.
25. [ ] Criar o `vg-hdd` nos 100 GB do HDD:
    ```
    pvcreate /dev/sdX3
    vgcreate vg-hdd /dev/sdX3
    lvcreate -l 100%FREE -n jogos vg-hdd
    mkfs.ext4 -m 1 /dev/vg-hdd/jogos
    ```
    Montar em `/mnt/jogos-hdd` (fstab por UUID).
    Repetir para o `vg-ssd` nos 65 GB do SSD 960, montado em `/mnt/jogos-ssd`.
26. [ ] Montar D: e E: via `ntfs3` (fstab por UUID).
27. [ ] Steam e bibliotecas.
28. [ ] Softwares do [doc 05](05-softwares.md).

## Facultativo: saves dos emuladores
29. [ ] No Windows: localizar os emuladores instalados e as pastas de save/progresso de cada um.
30. [ ] Rodar `scripts/windows/backup-saves-emuladores.ps1`. Ele gera um pacote por emulador (zip + `MAPA.md` com o destino no Linux) em `backup/`, que fica fora do Git.
31. [ ] No Linux: restaurar cada pacote no emulador correspondente e conferir se o progresso abre.
