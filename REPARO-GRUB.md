# Reparo do GRUB pelo live USB

> Arquivo temporário. Será removido quando o GRUB estiver funcionando.

**Situação (01/12):** a entrada "Manjaro" na placa-mãe funciona e o GRUB carrega, mas para no prompt **`grub>`**: falta o menu (`/boot/grub/grub.cfg`). Provavelmente a etapa final do instalador (carregador de boot) falhou no meio.

**Solução:** entrar no Manjaro instalado a partir do live (chroot), conferir a instalação e gerar o menu.

Tire uma foto da tela depois de cada bloco.

## 1. Boot no live
1. Pendrive conectado → ligar → **F11** → **UEFI: Generic Flash Disk**.
2. **Driver: proprietary** → **Boot**.
3. Abrir o **Console** (terminal).

## 2. Identificar as partições
```bash
lsblk -o NAME,SIZE,FSTYPE,PARTTYPENAME,MOUNTPOINTS
```
No disco de **~447G**:

| Partição | Tamanho | FSTYPE | O que é |
|---|---|---|---|
| `sdX1` | 100M | vfat | EFI do Windows (**não mexer**) |
| `sdX5` | 1G | vfat | EFI nova (GRUB) |
| `sdX6` | 50G | btrfs | Manjaro instalado |

## 3. Entrar no sistema instalado
```bash
sudo manjaro-chroot -a
```
Se perguntar qual sistema, escolha o Manjaro. O prompt muda (ex.: `sh-5.2#`).

Se der erro ou não encontrar nenhum sistema, use o modo manual (troque `X` pela letra do disco):
```bash
sudo mount -o subvol=@ /dev/sdX6 /mnt
sudo mount /dev/sdX5 /mnt/boot/efi
sudo manjaro-chroot /mnt
```

## 4. Conferir a instalação
```bash
findmnt /boot/efi
ls /boot
cat /etc/fstab
```
Esperado:
- `findmnt` mostra **`/dev/sdX5`**. ⚠️ **Se mostrar `sdX1`, pare e mande foto.**
- `ls /boot` mostra arquivos **`vmlinuz-…`** e **`initramfs-…`**, mais a pasta `grub`.
- `fstab` tem linhas para **`/`** (btrfs) e **`/boot/efi`** (vfat).

Se faltar o `initramfs-…`, gere com `mkinitcpio -P`.

## 5. Reinstalar o GRUB e gerar o menu (com o Windows)
Só rode depois de confirmar no passo 4 que o `/boot/efi` é o **`sdX5`**.

```bash
ls -l /boot/grub/grub.cfg
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Manjaro --no-nvram --recheck
pacman -Q os-prober || pacman -S --noconfirm os-prober
grep -q '^GRUB_DISABLE_OS_PROBER=false' /etc/default/grub || echo 'GRUB_DISABLE_OS_PROBER=false' >> /etc/default/grub
update-grub
```
- O `ls` só registra se o menu já existia (para o diagnóstico). "No such file" é esperado.
- O `grub-install` deve terminar com **"Installation finished. No error reported."** O `--no-nvram` mantém a entrada da placa criada pelo Windows, que já funciona.

O `update-grub` deve mostrar:
- **"Found linux image: /boot/vmlinuz-…"**
- **"Found Windows Boot Manager on /dev/sdX1…"**

## 6. Log do instalador (para o diagnóstico)
```bash
ls /var/log/ | grep -i -E 'calamares|install'
grep -i -E 'error|fail' /var/log/installation.log | tail -20
```
Se o arquivo não existir, tudo bem: tire a foto mesmo assim.

## 7. Sair e reiniciar
```bash
exit
sudo reboot
```
Tire o pendrive quando a tela apagar. **Esperado:** menu do GRUB com **Manjaro** e **Windows Boot Manager**.

Se algo sair diferente, volte ao Windows (**F11 → Windows Boot Manager**) e mande as fotos.
