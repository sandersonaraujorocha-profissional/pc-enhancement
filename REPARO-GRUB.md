# Reparo do GRUB pelo live USB

> Arquivo temporário. Será removido quando o GRUB estiver funcionando.

**Problema:** o GRUB está instalado em `\EFI\Manjaro\grubx64.efi`, na EFI nova de 1 GB, mas a placa-mãe não tem a entrada "Manjaro" registrada e só conhece o Windows.

**Solução:** entrar no Manjaro instalado a partir do live (chroot), registrar o GRUB de novo e instalar uma cópia no caminho de fallback.

Tire uma foto da tela depois de cada bloco de comandos.

## 1. Boot no live
1. Pendrive conectado → ligar → **F11** → **UEFI: Generic Flash Disk**.
2. **Driver: proprietary** → **Boot**.
3. Abrir o **Console** (terminal). Se aparecer a tela de boas-vindas, pode fechar.

## 2. Identificar as partições
```bash
lsblk -o NAME,SIZE,FSTYPE,PARTTYPENAME,MOUNTPOINTS
```
Procure o disco de **~447G** (o Kingston 480). Nele devem existir:

| Partição | Tamanho | FSTYPE | O que é |
|---|---|---|---|
| `sdX1` | 100M | vfat | EFI do Windows (**não mexer**) |
| `sdX5` | 1G | vfat | EFI nova (GRUB) |
| `sdX6` | 50G | btrfs | Manjaro instalado |

Anote a letra do disco (o `X`: `sda`, `sdb` ou `sdc`).

## 3. Entrar no sistema instalado
```bash
sudo manjaro-chroot -a
```
- Se perguntar qual sistema, escolha o número do Manjaro.
- O prompt muda para algo como `sh-5.2#`. A partir daqui, você está **dentro do Manjaro instalado**.

Confira se a EFI nova está montada:
```bash
findmnt /boot/efi
ls /boot/efi/EFI
```
Deve aparecer `/dev/sdX5` e a pasta `Manjaro`. **Se aparecer `sdX1` ou nada, pare e mande uma foto.**

## 4. Registrar o GRUB e criar o fallback
```bash
grub-install --target=x86_64-efi --efi-directory=/boot/efi --bootloader-id=Manjaro --recheck
grub-install --target=x86_64-efi --efi-directory=/boot/efi --removable
```
Os dois devem terminar com **"Installation finished. No error reported."**
- O 1º registra a entrada "Manjaro" na placa-mãe.
- O 2º copia o GRUB para `\EFI\BOOT\BOOTX64.EFI` da EFI nova, o caminho que a placa procura mesmo sem entrada registrada.

## 5. Fazer o GRUB enxergar o Windows
```bash
pacman -Q os-prober
echo 'GRUB_DISABLE_OS_PROBER=false' >> /etc/default/grub
update-grub
```
- O `update-grub` deve mostrar uma linha **"Found Windows Boot Manager on /dev/sdX1…"**.
- Se o `pacman -Q os-prober` disser que o pacote não está instalado: `pacman -S os-prober` e depois o `update-grub` de novo.

## 6. Conferir a entrada na placa-mãe
```bash
efibootmgr
```
Deve aparecer uma linha **"Manjaro"**, e o número dela deve ser o primeiro em `BootOrder`.

## 7. Sair e reiniciar
```bash
exit
sudo reboot
```
Tire o pendrive quando a tela apagar.

**Esperado:** aparece o menu do GRUB com **Manjaro** e **Windows Boot Manager**.

**Se ainda entrar direto no Windows:** volte ao Windows e me mande as fotos. O próximo passo é ajustar a ordem de boot ou o fallback.
