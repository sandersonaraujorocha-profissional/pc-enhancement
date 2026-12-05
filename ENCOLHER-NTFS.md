# Encolher D: e E: além da `$Mft` (pelo Manjaro)

> Arquivo temporário. Será removido quando os dois encolhimentos estiverem concluídos.

## Contexto (05/12, sessão do Windows)
- Pedido do dono: **D: −150 GiB** e **E: −150 GiB**. O C: fica como está.
- O Windows não consegue: a `$Mft` trava o encolhimento (máximo de hoje: D: 3,6 GB, E: 45,6 GB). Espaço livre não é o problema (D: 202 GB livres, E: 224 GB).
- O dono **autorizou o risco ao NTFS do D: e do E:, sem backup**.
- Ferramenta: **GParted** (`ntfsresize` por baixo). O manual diz que ele realoca qualquer dado, exceto o primeiro pedaço da `$Mft`; nesse caso ele limita o encolhimento a um tamanho seguro em vez de arriscar.

## Regras
- Uma partição por vez. Primeiro o **D:** (SSD, mais rápido); o **E:** só depois do D: validado no Windows.
- **Nunca interromper** uma operação em andamento: sem desligar, sem suspender.
- Simular antes. Se a simulação não permitir os 150 GiB, **parar e reportar** (não aceitar um valor menor sem o dono decidir).
- Não mexer em C:, nas EFIs nem nas partições Linux.

## 1. Preparação no Manjaro
O `ntfsresize` fica no pacote **`ntfsprogs`** (não vem no `ntfs-3g`). GParted e ntfsprogs instalados em 2026-12-05.
```bash
pacman -Q ntfsprogs gparted || sudo pacman -S --needed ntfsprogs gparted
lsblk -o NAME,SIZE,FSTYPE,LABEL,MOUNTPOINTS,MODEL
```
Identificar pelo **modelo/tamanho**: o D: é a partição NTFS de ~829 GiB no **KINGSTON SA400S37960G**; o E: é a NTFS de ~1763 GiB no **WDC WD20EZAZ**.

```bash
sudo umount /mnt/win-d /mnt/win-e
```

## 2. Simulação (nada é alterado)
Para cada partição (`/dev/sdXN` = NTFS do D: ou do E:):
```bash
sudo ntfsresize --info /dev/sdXN
```
- A linha **"You might resize at … bytes or … MB"** é o menor tamanho possível.
- Alvo do D: ≈ **679 GiB** (829,24 − 150). Alvo do E: ≈ **1613 GiB** (1763,00 − 150).
- Se o menor tamanho possível for **maior** que o alvo, parar e reportar.

Teste completo sem alterar (tamanho em **MB decimais**; use o alvo convertido: GiB × 1073,74):
```bash
sudo ntfsresize --no-action --size <alvo_em_MB>M /dev/sdXN
```
Deve terminar com **"The read-only test run ended successfully."**

### Resultado da simulação do D: (2026-12-05)
- `/dev/sdc2` (serial `50026B778530A57D`), 890.386 MB, em uso 672.802 MB (75,6%).
- Mínimo possível: 672.802 MB. Alvo: 729.324.453.888 bytes (679,24 GiB) → viável.
- Realocação necessária: 119.089 MB. `--no-action`: "The read-only test run ended successfully."

### Resultado da simulação do E: (2026-12-05)
- `/dev/sda2` (WDC, serial `WD-WXM2AA0DJSKK`), 1.893.007 MB, em uso 1.651.908 MB (87,3%).
- Mínimo possível: 1.651.908 MB. Alvo: 3.382.706.176 setores = 1.731.945.562.112 bytes (1613,00 GiB) → viável.
- Realocação necessária: 127.994 MB (no HDD SMR; pode levar horas). `--no-action`: "The read-only test run ended successfully."
- Depois do encolhimento, o E: fica com ~80 GB livres.

## 3. Encolher com o GParted
1. Abrir o **GParted** e escolher o disco certo (canto superior direito).
2. Botão direito na partição NTFS → **Redimensionar/Mover**.
3. **Espaço livre a seguir (MiB): 153600** (= 150 GiB). Os outros campos se ajustam sozinhos. Conferir que **"Espaço livre a preceder" = 0**.
4. **Redimensionar/Mover** → ícone ✔ **Aplicar** → confirmar.
5. Esperar terminar. No SSD, minutos; no HDD (SMR), pode levar **horas** se houver muito dado no fim.
6. Ler o resultado e salvar o log do GParted (botão "Salvar detalhes") se houver aviso.

### D: encolhido (2026-12-05, opção A: script com `ntfsresize` + `sfdisk`, como o GParted faz)
- 08:45–09:18 (33 min; o A400 caiu de ~147 para ~28 MB/s após esgotar o cache). `ntfsresize` código 0: "Successfully resized NTFS on device '/dev/sdc2'".
- `sdc2` agora 1.424.461.824 setores (679,24 GiB); volume NTFS 729.324.450.304 bytes ≤ partição 729.324.453.888 bytes. **150,00 GiB livres** entre `sdc2` e `sdc3`.
- Backup da tabela antes: `cache/backup-gpt-sdc-antes-encolher-d-20261205.sfdisk`. Log: `cache/encolher-d-20261205.log`.
- **Validado no Windows (2026-12-05):** `chkdsk D: /f /x` sem problemas, marca de sujo desligada, `Repair-Volume -Scan` = NoErrorsFound, 150,00 GB não alocados.
- Próximo: passo 5 (dar o espaço ao `vg-ssd`). Depois, o E:.

### E: com monitor de progresso (preparado em 2026-12-05)
Arquivos em `scripts/linux/encolher-ntfs/`: `encolher-e.sh` (mesmo método do D:, grava também a saída bruta com o percentual em `cache/encolher-e-20261205.progresso`), `monitor.py` + `monitor.html` (página que atualiza a barra a cada 1 s; só lê o arquivo, escuta só em 127.0.0.1).
```bash
cd ~/git/pc-enhancement/scripts/linux/encolher-ntfs
systemd-run --user --unit monitor-encolher-e python3 -I $PWD/monitor.py   # monitor, como usuário
xdg-open http://127.0.0.1:8765
pkexec systemd-run --unit encolher-e --collect \
  systemd-inhibit --what=sleep:shutdown:idle --who=encolher-e --why="ntfsresize no E:" $PWD/encolher-e.sh
```
Fechar a página ou parar o monitor não interrompe o encolhimento.

### E: encolhido (2026-12-05)
- 10:36–11:18 (42 min, incluindo 128 GB realocados no HDD). `ntfsresize` código 0: "Successfully resized NTFS on device '/dev/sda2'".
- `sda2` agora 3.382.706.176 setores (1613,00 GiB; fim no setor 3.382.738.943); volume NTFS 1.731.945.558.528 bytes ≤ partição 1.731.945.562.112 bytes. **150,00 GiB livres** entre `sda2` e `sda3` (setores 3.382.738.944–3.697.311.743). O kernel já usa o tamanho novo (`partx -u`).
- A conferência final não mostrou as linhas do `ntfsresize --info` (provavelmente recusado pela verificação agendada para o Windows); fica para a validação no Windows.
- Backup da tabela antes: `cache/backup-gpt-sda-antes-encolher-e-20261205.sfdisk`. Log: `cache/encolher-e-20261205.log`.
- **Validado no Windows (2026-12-05):** `chkdsk E: /f /x` sem problemas (59,6 s), marca de sujo desligada, `Repair-Volume -Scan` = NoErrorsFound, Healthy, 150,00 GiB não alocados no disco 0.
- Próximo: passo 5 (dar o espaço ao `vg-hdd`).

## 4. Validar no Windows (antes da próxima partição)
1. Reiniciar no Windows. Se aparecer verificação de disco, **deixar terminar**.
2. Abrir o D: (ou E:) e alguns arquivos/jogos.
3. Sessão do Windows: conferir o espaço não alocado e rodar `Repair-Volume -Scan`.
4. Se o exame pedir correção offline (`NeedOfflineScanAndFix`), rodar `chkdsk <letra>: /f /x` (não é o disco do sistema; não precisa reiniciar).

## 5. Dar o espaço ao Linux (de volta no Manjaro)
Criar uma partição **Linux LVM** no espaço livre recém-criado (fica **antes** da partição LVM existente) e:
```bash
sudo pvcreate /dev/sdXM
sudo vgextend vg-<ssd|hdd> /dev/sdXM
sudo lvextend -r -l +100%FREE /dev/vg-<ssd|hdd>/jogos
```
Remontar D:/E: (`sudo mount -a`), conferir `df -h`, rodar o inventário e registrar no diário.

### D: concluído (2026-12-05)
- `sdc4` (setores 1.424.494.592–1.739.067.391, 150 GiB) adicionada ao `vg-ssd`; `vg-ssd/jogos` com 215 GiB e ext4 redimensionado montado.
- Com o disco em uso, o `sfdisk --append --no-reread` já registra a nova partição no kernel; o `partx --add` depois dá erro e pode ser ignorado se `/sys/class/block/sdX4` existir com início/tamanho certos.
- Próximo: E: (HDD), seguindo do passo 1.

### E: concluído (2026-12-05)
- `sda4` (setores 3.382.738.944–3.697.311.743, 150 GiB, nome `vg-hdd-2`) adicionada ao `vg-hdd`; `vg-hdd/jogos` com 250 GiB e ext4 redimensionado montado (`/mnt/jogos-hdd`: 246G, 155G livres).
- Backup da GPT antes: `cache/backup-gpt-sda-antes-expandir-jogos-hdd-20261205.sfdisk`. Log: `cache/expandir-jogos-hdd-20261205.log`.
- **Os dois encolhimentos estão concluídos**; este roteiro pode ser removido.
