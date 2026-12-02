# 03 – Ciclo de expansão

Repetir quantas vezes quiser.

1. [ ] No Linux: garantir que o que sai do Windows já funciona no Linux. Jogos da Steam: baixar de novo pela biblioteca Linux. Outros arquivos: copiar do NTFS (montado só leitura). Só então, no Windows, desinstalar ou apagar a cópia do NTFS.
2. [ ] No Windows: Gerenciamento de Disco → Diminuir volume. Deixar o espaço não alocado.
3. [ ] No Linux: criar uma partição no espaço não alocado (`gdisk` ou GNOME Discos), sem formatar.
4. [ ] Adicionar ao pool do disco:
   - **SSD 480 GB (sistema, Btrfs):**
     ```
     sudo btrfs device add /dev/sdXN /
     sudo btrfs filesystem usage /
     ```
   - **D: ou E: (jogos, LVM + ext4):**
     ```
     sudo pvcreate /dev/sdXN
     sudo vgextend vg-<disco> /dev/sdXN
     sudo lvextend -r -l +100%FREE /dev/vg-<disco>/jogos
     df -h
     ```
     Na primeira vez em D:, criar o `vg-ssd` como no [guia, passo 25](02-guia-instalacao.md).
5. [ ] Conferir que o Windows continua iniciando.
6. [ ] Rodar o inventário (`scripts/linux/inventario-discos.sh`), registrar no [diário](diario.md), commit e push.
