# 05 – Softwares (Windows → Linux)

Coluna **Prioridade**: marcar `essencial` ou `desejável` (pendência 17).

| Hoje | No Linux | Risco ou nuance | Prioridade |
|---|---|---|---|
| Google Remote Desktop | Externo: **RustDesk**. Só LAN: **Sunshine/Moonlight** e **GNOME Remote Desktop** | RustDesk no Wayland: validar o acesso sem aceitar na tela local | |
| Sunshine | Nativo, transmitindo em 1080p | NVENC da GTX 1650 sem AV1. Captura KMS via `setcap cap_sys_admin+p` | |
| Lossless Scaling | `lsfg-vk` 2.0 (AUR, + `lib32-lsfg-vk` para jogos 32 bits) + FSR do gamescope para a escala | Na Steam, o LS precisa estar no ramo beta **`lsfg-vk`**. Indicar o caminho do `lsfg-vk.dll` na interface. Perfil por executável do jogo | essencial |
| MSI Afterburner | MangoHud + GOverlay (atalho Shift+F12). Instalados em 2026-12-03, com `lib32-mangohud` | Só monitoramento. Ligar por jogo: `mangohud %command%` | essencial |
| Gerenciador de Tarefas / monitor no canto da tela | **Vitals** (extensão GNOME na barra superior: CPU, RAM, temperaturas, rede, armazenamento) + **Mission Center** (janela com gráficos, GPU NVIDIA e processos). Ambos no repositório oficial | Só monitoramento | essencial |
| Docker | Docker Engine + Compose, dados no subvolume `@docker` | — | |
| Godot | Nativo | — | |
| OBS | Nativo, com NVENC | Precisa do driver NVIDIA proprietário | |
| Blender | Nativo, com CUDA/OptiX | Precisa do driver NVIDIA proprietário | |
| VSCode | `visual-studio-code-bin` (AUR, build da Microsoft) | O `code` do repo oficial não tem o marketplace da Microsoft | |
| qBittorrent | Nativo | — | |
| 7-Zip | `7zip` 26.06 (oficial, já instalado): comando `7z`, usado pelo Arquivos para Extrair/Comprimir. Janela no estilo 7-Zip: **PeaZip** 11.4 (repositório oficial, instalado em 2026-12-03) | Não há interface gráfica oficial do 7-Zip no Linux | essencial |
| Free Download Manager | Nativo (AUR `freedownloadmanager`, pacote do site oficial) + extensão do Chrome | Em 2020–2022 o site entregou a alguns usuários de Linux um `.deb` com backdoor (corrigido pelo fabricante em 2023). Conferir o PKGBUILD a cada atualização | essencial |
| Chrome | `google-chrome` (AUR) | — | |
| Controle Xbox (cabo) | Kernel (`xpad`) | — | |
| DS4 / DualSense (Bluetooth) / genéricos | Kernel (`hid-playstation`/`hid-sony`) + InputPlumber (emula XInput). Pareamento: parear de novo em cada sistema. | Genéricos variam | |
| Jogos Windows (Steam) | Proton | Anti-cheat | essencial |
| Jogos Windows locais (não Steam) | **Heroic** 2.22.4 (repositório oficial, instalado em 2026-12-05, + `umu-launcher` para o Proton), só com jogos adicionados à mão (sideload), sem login em loja. Jogos em `/mnt/jogos-ssd/Games/PC` ou `/mnt/jogos-hdd/Games/PC` (a organização do dono), um prefixo por jogo em `/mnt/jogos-ssd/Heroic/Prefixos`, atalho no menu de aplicativos pelo serviço do usuário `heroic-atalhos` (o automático do Heroic 2.22.4 falha com jogos sideload), nunca na Steam. Letras de unidade nos prefixos: só C:, D: (`/mnt/jogos-ssd/Games/PC`) e E: (`/mnt/jogos-hdd/Games/PC`), mais letras que apontem para dentro dessas pastas; o resto (Z: = /, X: = pasta pessoal, W: = `/mnt`, S: = raiz do disco) é removido pelo vigia `heroic-letras` (`scripts/linux/heroic/letras.py`, confere a cada 1 s) e pelo script antes do jogo (`antes-do-jogo.sh`, padrão global). Log: `~/.local/state/Heroic/logs/letras.log` | Protege contra malware genérico de Windows e contra acidentes, mas não é sandbox. Jogo fora das pastas mantém as letras (aviso no log). Jogo já rodando sem D:/E: só é limpo quando fecha. Heroic 2.22.4: na primeira execução de um jogo recém-adicionado o script não roda (bug), por isso o vigia. Instaladores (ex.: .NET) devem ser copiados para o `drive_c` do prefixo e rodados pelo "Run EXE on Prefix": sem X:/Z: o prefixo não enxerga `~/.cache` (o winetricks pode falhar). Mods via `dinput8.dll`: `WINEDLLOVERRIDES=dinput8=n,b`. Servidor local em porta < 1024: trocar a porta no programa (ex.: TCU 443 → 8443) Sem interesse em Epic/GOG/EA | essencial |
| Controle como mouse/teclado no desktop (sem a Steam aberta) | **AntiMicroX** 3.6.2 (repositório oficial, instalado em 2026-12-05): conjuntos (sets) alternados pelo botão central; perfil automático por aplicativo | Não esconde o controle dos jogos: usar o conjunto vazio ao jogar e não combinar com o Steam Input | essencial |
| Modo jogo/desktop pelo controle | gamescope-session + Steam Input | Montagem manual | |
| Overlay de ações | Ver [futuro-overlay](futuro-overlay.md) | — | |
| Parsec | Descartado | Sem host Linux | — |
