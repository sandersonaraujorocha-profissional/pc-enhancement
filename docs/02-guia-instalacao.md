# 02 – Guia de instalação

Pré-requisito: o portão da [lista de pendências](pendencias.md) liberado.

## Windows
1. [ ] C: com ≥ 90 GB livres.
2. [ ] `powercfg /h off` (admin). Desliga a hibernação e a Inicialização Rápida.
3. [ ] Desativar o pagefile em C: e a Restauração do Sistema (temporariamente).
4. [ ] `chkdsk C: /f` (admin) e reiniciar.
5. [ ] Gerenciamento de Disco → C: → Diminuir volume em **61 440 MB**. Deixar o espaço não alocado.
6. [ ] Reativar o pagefile.
7. [ ] Gravar o pendrive do Manjaro GNOME.

## BIOS
8. [X] Secure Boot já desativado (pendência 4).
9. [ ] Dar boot pelo pendrive (UEFI).

## Instalação (Calamares)
10. [ ] Manual partitioning:
    - espaço não alocado do SSD 480 GB → Btrfs, **60 GB no início do espaço livre**, `/`
    - deixar **1 GB não alocado** no fim, encostado no Recovery (pendência 11)
    - EFI existente (100 MB) → `/boot/efi`, **sem formatar**
11. [ ] Instalar e reiniciar.
12. [ ] Conferir que o GRUB lista o Manjaro e o Windows (`os-prober`) e que os dois iniciam.

## Pós-instalação
13. [ ] Relógio: o Windows já está em UTC (pendência 10). No Linux, manter o padrão (`timedatectl` deve mostrar `RTC in local TZ: no`).
14. [ ] Ajustar os subvolumes (`@log`, `@cache`, `@docker`) e as opções de montagem.
15. [ ] Timeshift em modo Btrfs, só `@`, mais `timeshift-autosnap-manjaro`.
16. [ ] Drivers NVIDIA via `mhwd`.
17. [ ] Criar o `vg-hdd` nos 63 GB do HDD:
    ```
    pvcreate /dev/sdX3
    vgcreate vg-hdd /dev/sdX3
    lvcreate -l 100%FREE -n jogos vg-hdd
    mkfs.ext4 -m 1 /dev/vg-hdd/jogos
    ```
    Montar em `/mnt/jogos-hdd` (fstab por UUID).
18. [ ] Montar D: e E: via `ntfs3` (fstab por UUID).
19. [ ] Steam e bibliotecas.
20. [ ] Softwares do [doc 05](05-softwares.md).

## Facultativo: saves dos emuladores
21. [ ] No Windows: localizar os emuladores instalados e as pastas de save/progresso de cada um.
22. [ ] Rodar `scripts/windows/backup-saves-emuladores.ps1`. Ele gera um pacote por emulador (zip + `MAPA.md` com o destino no Linux) em `backup/`, que fica fora do Git.
23. [ ] No Linux: restaurar cada pacote no emulador correspondente e conferir se o progresso abre.
