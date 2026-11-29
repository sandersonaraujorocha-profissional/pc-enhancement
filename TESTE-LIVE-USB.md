# Teste no live USB (pendência 16)

> Arquivo temporário de orientação. Será removido depois do teste.

## Links oficiais
- Manjaro GNOME 26.1.0 (x86_64 / x64):
  - Página: https://manjaro.org/products/download/x86
  - ISO: https://download.manjaro.org/gnome/26.1.0/manjaro-gnome-26.1.0-260812-linux71.iso
- Rufus 4.16:
  - Site: https://rufus.ie/pt_BR/
  - Download: https://github.com/pbatard/rufus/releases/download/v4.16/rufus-4.16.exe

Baixe só desses endereços.

## 1. Conferir a ISO
1. Na página do Manjaro, no GNOME, clique em **"More"** e copie o **SHA256**.
2. No PowerShell:
   ```powershell
   Get-FileHash "E:\Download\SO\manjaro-gnome-26.1.0-260812-linux71.iso" -Algorithm SHA256
   ```
3. Os dois códigos precisam ser **idênticos**. Se não forem, baixe de novo.

## 2. Conferir o Rufus
Botão direito no `.exe` → Propriedades → **Assinaturas Digitais**. O assinante precisa ser **"Akeo Consulting"**.

## 3. Gravar o pendrive
⚠️ **Tudo no pendrive será apagado.** Desconecte outros pendrives e HDs externos.

| Campo | Valor |
|---|---|
| Dispositivo | Pendrive de 8 GB |
| Seleção de boot | ISO do Manjaro |
| Esquema de partição | **GPT** |
| Sistema de destino | **UEFI (não CSM)** |

Clique em INICIAR, escolha **"Gravar em modo Imagem DD"** e espere aparecer PRONTO.

## 4. Dar boot
1. Reinicie e aperte **F11** (ou **F12** ou **F8**).
2. Escolha **UEFI: [pendrive]**.
3. Na tela do Manjaro: **Driver → proprietary** e depois **Boot**.

## 5. (Opcional) Claude Code no live
Tudo some ao desligar. No terminal:
```bash
curl -fsSL https://claude.ai/install.sh | bash
git clone https://github.com/sandersonaraujorocha-profissional/pc-enhancement.git
cd pc-enhancement && claude
```
O repositório é privado. O clone pelo HTTPS pede login no GitHub (usuário + token pessoal, ou `gh auth login`).

## 6. Testes
| # | Teste | Como | Resultado |
|---|---|---|---|
| 1 | Vídeo 4K e escala | Configurações → Telas → 200%, depois 150% | |
| 2 | Driver NVIDIA | `nvidia-smi` deve mostrar a GTX 1650 | |
| 3 | Rede | Abrir um site no Firefox | |
| 4 | Som HDMI | Configurações → Som → saída da TV → testar | |
| 5 | Controle Xbox (cabo USB) | Conectar o cabo. `cat /proc/bus/input/devices \| grep -i xbox` deve listar o controle | |
| 6 | DS4 e DualSense (Bluetooth) | Configurações → Bluetooth → parear cada um (PS + Share/Create até piscar). Depois, `cat /proc/bus/input/devices \| grep -i -A1 "wireless controller\|dualsense"` deve listar os dois | |
| 7 | Dongle Bluetooth: detecção | `lsusb` deve mostrar `2b89:8761` (Realtek RTL8761B), e `bluetoothctl show` deve listar um "Controller" | |
| 8 | Controles respondendo | `sudo pacman -Sy --noconfirm evtest && sudo evtest`, escolher cada controle e apertar botões (Ctrl+C para sair) | |

⚠️ **Parear no live desfaz o pareamento no Windows** (cada sistema gera a sua chave). Depois do teste, pareie de novo no Windows. Na instalação definitiva, as chaves serão copiadas com o `bt-dualboot`.

Se o Bluetooth aparecer desligado ou sem controller: rodar `sudo systemctl start bluetooth` e testar de novo. Se mesmo assim não funcionar, anotar a saída de `lsusb` e de `sudo dmesg | grep -i blue`.

Ficam para depois da instalação: RustDesk e Sunshine.

## 7. Voltar
Desligue, tire o pendrive e ligue no Windows. Leve o resultado de cada teste.
