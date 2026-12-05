# Diário

## 2026-11-28
- Planejamento concluído: estratégia de pools (Btrfs no sistema, LVM + ext4 nos jogos), Manjaro GNOME.
- Inventário de hardware e de discos.
- Caches de C: medidos (~40 GB recuperáveis sem tocar em Downloads).
- Pendências concluídas: 1 (SSH), 2 (identidade do Git), 8 (pendrive), 9 (GPU) e 19 (distro).
- Repositório criado.
- O inventário mostra 140 GB livres em C:. Pendência 6 concluída e a limpeza (18) passou a ser opcional.
- Checagens de admin: BitLocker desligado, Secure Boot desativado, EFI com 61 MB livres. Pendências 3, 4 e 5 concluídas.
- Pendência 11 decidida: 1 GB livre antes do Recovery.
- Pendência 10: Windows configurado com RTC em UTC (RealTimeIsUniversal=1).
- Depois do reinício, a hora ficou 3 h atrasada (RTC ainda em hora local e W32Time parado). O W32Time passou a iniciar automático, com NTP.br, e a hora foi conferida.
- Pendência 15: SMART dos 3 discos ok (CrystalDiskInfo). O HDD é SMR.
- Criada a pendência 24: limpeza de D: e E: pelo usuário antes de continuar.
- D: e E: verificados (chkdsk/Repair-Volume sem erros). E: encolhido em 37 GB: o HDD tem 100 GB contíguos não alocados para o futuro vg-hdd. E: fica com 1.763 GB, 172 GB livres.
- D: liberado: diário USN recriado e D: encolhido em 65 GB (o limite era 68,6 GB por causa da $Mft). O SSD 960 tem 65 GB não alocados para o futuro vg-ssd. O restante entra numa rodada futura.
- Diagnóstico da instabilidade do Bluetooth e do 2,4 GHz registrado. Pendência 25 criada (opcional, pós-instalação). O Bluetooth precisa funcionar de qualquer forma.
- Pendrive do live gravado: ISO Manjaro GNOME 26.1.0 conferida pelo SHA256 do site, gravada com o Rufus em modo DD, partição MISO_EFI com bootx64.efi presente.
- Controles despareados. Decisão: parear de novo em cada sistema (o bt-dualboot fica opcional). Pausa: retomar pela pendência 16 (boot no live USB).

## 2026-11-29
- Teste no live USB concluído: tudo funcionou (controles validados pelo Gamepad Tester). Pendência 16 concluída e portão para encolher C: liberado. Testes de acesso remoto movidos para a pendência 20.
- C: encolhido em 55 GB, o máximo permitido pela $Mft. Antes: hibernação desligada, pagefile movido temporariamente para o D:, ponto de restauração de 28/11 apagado e diário USN recriado. Decisão: Linux com 50 GB, ~5 GB não alocados antes do Recovery. Faltam o ponto de restauração novo e o pagefile de volta ao C:.
- Ponto de restauração 'Antes do dual boot Manjaro' criado. Pagefile de volta ao gerenciamento automático (C:). Windows pronto para a instalação.
- Preparação do Windows concluída e conferida depois do reinício. Próxima sessão: instalação do Manjaro e retomada pelo Linux.

## 2026-11-30
- Manjaro instalado: EFI nova de 1 GB (o instalador recusou a de 100 MB) + btrfs de 50 GB, ~4 GB livres antes do Recovery.
- Problema: o GRUB está em `\EFI\Manjaro\grubx64.efi`, mas a placa-mãe não tem a entrada 'Manjaro' na NVRAM e entra direto no Windows. A BIOS não oferece 'Add Boot Option'. Reparo via live + chroot (`REPARO-GRUB.md`).
- Entrada de firmware 'Manjaro' criada pelo Windows (bcdedit) em vez do reparo via live: {d61adafd-9683-11f1-a606-0024039e7597} → \EFI\Manjaro\grubx64.efi (EFI nova), primeira na ordem de boot. Backup da BCD em C:\Users\ghost\bcd-backup\bcd-20261130-193438. Para desfazer: bcdedit /delete {d61adafd-9683-11f1-a606-0024039e7597}. Falta confirmar se a entrada sobrevive ao reinício.

## 2026-12-01
- A entrada 'Manjaro' criada via bcdedit sobreviveu ao reinício e aparece na BIOS. O GRUB carrega, mas para no prompt 'grub>': falta o grub.cfg (etapa de bootloader do instalador incompleta). Próximo: live + chroot, conferir a instalação e update-grub com os-prober (REPARO-GRUB.md).
- Reinstalação do Manjaro (outra sessão): agora há um /boot ext4 separado (disco 1, partição 7, 1 GB) além da btrfs de 50 GB (partição 6). GRUB instalado com --no-nvram. Depois disso o Windows voltou a iniciar direto e o Manjaro sumiu do F11.
- Causa: a EFI de 1 GB (partição 5) foi recriada, com um volume novo {0919ddcb-aee9-4e1b-8325-426e7fefa565}. A entrada {d61adafd-9683-11f1-a606-0024039e7597} ficou com 'device unknown' e a placa a tirou da ordem de boot.
- Correção pelo Windows (bcdedit, só na cópia 'Manjaro'; {bootmgr} intacto): device → EFI de 1 GB atual, path \EFI\Manjaro\grubx64.efi, primeira na ordem de boot. Backup: C:\Users\ghost\bcd-backup\bcd-20261201-073752 (desfazer: bcdedit /import <backup>). Falta testar o reinício: se parar em 'grub>', gerar o grub.cfg pelo live (update-grub).
- Dual boot confirmado: o GRUB (menu, timeout 5, os-prober) lista Manjaro e Windows e os dois iniciam. Teclado ABNT2 certo depois de ajuste manual nas configurações do GNOME; idioma em português.
- Primeira sessão no Manjaro: chave SSH própria para o GitHub, Claude Code e VS Code instalados. Para isso houve um `pacman -Syu` (com `base-devel`): kernel 7.1 → 7.3 (`linux73` + `linux73-nvidia-open`), GRUB 2.14 → 2.16, systemd 262. O sistema reiniciou bem depois disso.
- Conferência só de leitura: fstab por UUID com `@`, `@home`, `@cache`, `@log` (zstd:1, sem `noatime`) e `/boot` ext4; sem swap/zram; driver NVIDIA em uso; RTC em UTC; Timeshift instalado mas não configurado.
- Diagnóstico: o firmware dá `efi: Error mapping PA …` e o Linux não acessa as variáveis EFI. Isso explica a falha do instalador no carregador de boot e a falta da entrada "Manjaro" na NVRAM. Pendência 26 criada (opcional).
- O LibreOffice marcado no instalador não foi instalado: a instalação parou no carregador de boot, antes da etapa de pacotes. Nenhum resto do live ficou instalado. Pendência 28.
- O GRUB 2.16 deixou um `/etc/default/grub.pacnew`. Pendência 27.
- Tecla Super só abria o menu com o Super direito (`overlay-key = 'Super_R'`). Corrigido para `'Super'` (`gsettings`, reversível).
- Docs atualizados: layout real do disco, `/boot` separado e seu efeito nos snapshots do Timeshift (guia, passo 23).
- Dual boot confirmado: removidos os roteiros temporários `REPARO-GRUB.md` e `PRIMEIRO-BOOT.md` (continuam no histórico do Git).

## 2026-12-02
- Saúde conferida: boot normal, nenhum serviço com falha, btrfs sem erros, GPU ok. Avisos de log benignos (ACPI da BIOS, `irq 7` do GPIO AMD, chaveiro não destravado pelo login automático).
- Passo 22, bloco 1 (via `pkexec`): subvolume `@docker` criado e montado em `/var/lib/docker`, `noatime` em todas as montagens btrfs. A primeira tentativa foi revertida automaticamente porque o `findmnt --verify` acusou um erro antigo do instalador (`/boot/efi` antes de `/boot` no fstab); corrigida a ordem, passou. Backup: `/etc/fstab.bak-20261201`.
- Encontrado um snapshot do Timeshift criado pelo autosnap antes do `pacman -Syu` de 01/12 (kernel 7.1). Registrado no guia, passo 23: não restaurar sem refazer o `/boot`.
- Snapshot de 01/12 inspecionado (montagem somente leitura): só o `@`, sistema recém-instalado com kernel 7.1, sem VS Code (instalado 7 min depois), ~6,9 GiB exclusivos. O Timeshift nunca tinha sido configurado; o autosnap criou o snapshot sozinho.
- Passo 23 concluído (via `pkexec`): hook `00-bootbackup` (cópia do `/boot` para `/.bootbackup` antes do autosnap, com anúncio na saída do pacman; 1,0 s na primeira vez, 0,1 s depois), Timeshift em modo btrfs (só `@`, autosnap até 3 + 2 semanais), `cronie` habilitado, snapshot base `2026-12-02_06-18-43` criado e o de 01/12 apagado com autorização. `update-grub` lista o snapshot no menu.
- Passo 22 concluído: swap em zram de 7,5 GB (zstd) ativa, com os ajustes de `sysctl` recomendados para zram. A swap precisou de um `systemctl start dev-zram0.swap` extra para subir sem reiniciar; no boot ela sobe sozinha.
- Passo 25 concluído com autorização: partição 3 (Linux LVM) criada no espaço livre do HDD (100 GiB) e do SSD 960 (65 GiB); `vg-hdd` e `vg-ssd` com LV `jogos` em ext4, montados em `/mnt/jogos-hdd` e `/mnt/jogos-ssd` (`nofail`, visíveis no Arquivos). Partições NTFS conferidas depois: mesmos UUIDs e posições. Backups das tabelas GPT em `~`. Inventário de discos regenerado no Linux.
- Decisão: os volumes de jogos ficam separados do sistema e entre si (regra 1); o crescimento é transparente dentro de cada disco (a pasta só aumenta a cada rodada do ciclo de expansão).
- O dono montou C:, D: e E: pelo Arquivos (udisks, driver `ntfs3`) e copiou BIOS, memory cards do PCSX2 e jogos de PS1/PS2 para `/mnt/jogos-ssd/Emu` e `/mnt/jogos-hdd/Games`. Teste manual antes do passo 26.
- DuckStation (`latest` de 2026-11-26) e PCSX2 v2.8.2 baixados como AppImage do GitHub oficial, SHA-256 conferido com o publicado. Ficam em `/mnt/jogos-ssd/Emu/Duckstation` e `/mnt/jogos-ssd/Emu/PCSX2`, em modo portátil (`portable.txt` / `portable.ini` ao lado do AppImage): configurações, saves e BIOS ficam na própria pasta.
- Teste manual concluído: BIOS, memory cards e jogos copiados funcionaram no DuckStation e no PCSX2. Atalhos criados pelo próprio sistema. DuckStation 100% portátil; o PCSX2 (AppImage) ignora o `portable.ini` e guarda configurações e estados salvos em `~/.config/PCSX2` (BIOS e memory cards apontam para o SSD).
- Estratégia definida pelo dono: partições do Windows só leitura no Linux; jogos copiados do NTFS para os volumes Linux conforme funcionarem; o espaço liberado no Windows vira expansão do Linux (ciclo de expansão).
- PCSX2 tornado portátil: conteúdo de `~/.config/PCSX2` movido para `/mnt/jogos-ssd/Emu/PCSX2` e `~/.config/PCSX2` virou link simbólico para lá; caminhos de BIOS e memory cards no `PCSX2.ini` passaram a relativos (`bios`, `memcards`). Backup antes da mudança: `/mnt/jogos-ssd/Emu/PCSX2-config-backup-20261202.tar`.
- Passo 26 concluído: C:, D: e E: no fstab com `ntfs3` somente leitura (D:/E: no boot, C: sob demanda), visíveis no Arquivos. Conferido: as três montam `ro` e recusam escrita. Antes disso, o Arquivos montava o NTFS com escrita.
- Passo 27 iniciado: `steam` e `lib32-vulkan-icd-loader` instalados do `multilib` (o driver Vulkan 32 bits é o `lib32-nvidia-utils`, que já estava instalado). Falta o primeiro login, as bibliotecas e o teste de migração de um jogo.
- Steam: login feito, Proton Experimental como ferramenta padrão (nas versões novas da Steam isso já liga o Steam Play para todos os títulos). Bibliotecas em `/mnt/jogos-ssd/SteamLibrary` e `/mnt/jogos-hdd/SteamLibrary`. Spin Rhythm XD confirmado nativo (binários ELF, roda no Steam Linux Runtime); Alice: Madness Returns baixando para testar o Proton.
- Decisão do dono: jogos da Steam não serão copiados do Windows, e sim baixados de novo no Linux; só outros arquivos são copiados manualmente do NTFS com o tempo. Guia (passo 27) e ciclo de expansão ajustados.
- Proton validado: Alice: Madness Returns (só Windows) rodou como esperado com o Proton Experimental.
- Pendências reorganizadas: primeiro o que o Claude executa, no fim o que depende da interação manual do dono. Pendência 28 (LibreOffice) removida a pedido do dono; o número 28 não será reutilizado.
- Pendência 13 reescrita (conferir e testar no Linux antes de desinstalar no Windows). Criada a 29 (controles e Bluetooth no sistema instalado). Pendência 23 mantida: ainda há saves de emuladores no Windows; será feito um script de backup no Windows.

## 2026-12-03
- Google Chrome 158.0.8127.107 instalado pelo AUR (`google-chrome`, mantenedor Christian Heusel): PKGBUILD lido antes, `.deb` oficial de `dl.google.com` com SHA-512 conferido, montado com `makepkg` pelo usuário e instalado com `pacman -U`. Dependência `ttf-liberation` instalada do repositório.
- Atenção: pacotes do AUR (Chrome e VS Code) não são atualizados pelo `pacman -Syu`, e o AUR está desligado no pamac.
- Doc 05: monitor de recursos no canto da tela adicionado como essencial (Vitals + Mission Center, repositório oficial).
- AUR ligado no pamac (`EnableAUR` e `CheckAURUpdates`; backup em `/etc/pamac.conf.bak-20261203`). Chrome e VS Code passam a ser atualizados pela loja.
- Doc 05: Free Download Manager (versão Linux oficial, pelo AUR) adicionado como essencial, por escolha do dono em vez do Persepolis.
- Softwares 1/13: lsfg-vk 2.0.0 + lib32-lsfg-vk instalados pelo AUR (versão compilada do código oficial, mantenedor Mark Wagie; escolhida porque o Alice: Madness Returns é 32 bits). Interface no menu: "Configure lsfg-vk". `lsfg-vk-cli healthcheck` ok.
- Problema: o Lossless Scaling da Steam está na versão 3.2.2, e o lsfg-vk 2.0 só reconhece o formato do LSFG 3.1 (`Unable to find base shader 'mipmaps' in DLL` no benchmark). Próximo: usar um ramo beta mais antigo do Lossless Scaling na Steam.
- Resolvido: o Lossless Scaling tem um ramo beta próprio, `lsfg-vk` ("Required files for lsfg-vk"), que instala `lsfg-vk.dll`. Benchmark em 1080p na GTX 1650, modo desempenho: 2x = 2,1 ms/quadro, 3x = 3,4 ms/quadro.
- lsfg-vk 2.0: liga sozinho quando o executável do jogo bate com um perfil (sem opção de inicialização na Steam). Configuração em `~/.config/lsfg-vk/conf.toml` pela interface "Configure lsfg-vk". Como o Lossless Scaling está em `/mnt/jogos-ssd/SteamLibrary`, o caminho do `lsfg-vk.dll` precisa ser informado na interface.
- Softwares 2/13: MangoHud 0.8.4 (+ `lib32-mangohud`) e GOverlay 1.9.4 instalados do repositório oficial. Ativar por jogo com `mangohud %command%` nas opções de inicialização da Steam; o GOverlay edita `~/.config/MangoHud/MangoHud.conf`.
- lsfg-vk: perfis "Alice" (`AliceMadnessReturns.exe`) e "Spin Rhythm" (`spinrhythm.x86_64`) criados direto no `~/.config/lsfg-vk/conf.toml` (2x, flow 0,85, modo desempenho; backup `conf.toml.bak-20261203`), validados com `lsfg-vk-cli validate`. A janela "Active In" da interface 2.0 abre sem botões/navegação; editar o arquivo com a interface fechada (ela regrava o arquivo inteiro ao salvar).
- Doc 05: 7-Zip adicionado como essencial. O `7zip` 26.06 oficial já está instalado (usado pelo Arquivos/Gerenciador de compactação); PeaZip proposto como janela no estilo 7-Zip.
- PeaZip 11.4.0 instalado do repositório oficial (interface para ver e manipular arquivos compactados, usando o 7-Zip por baixo).
- RPCS3 v0.0.44-20685 (AppImage oficial do `RPCS3/rpcs3-binaries-linux`, SHA-256 conferido com o publicado no GitHub) em `/mnt/jogos-ssd/Emu/RPCS3/rpcs3.AppImage`. Portátil pela pasta `rpcs3.AppImage.config` ao lado (XDG_CONFIG_HOME do runtime `uruntime`); nome fixo para valer nas atualizações, versão em `VERSAO.txt`. Cache de shaders segue em `~/.cache/rpcs3`. No Windows, o RPCS3 está em `D:\Games\Emu\RPCS3`.
- RPCS3 confirmado portátil (`--version` gravou em `rpcs3.AppImage.config/rpcs3`, nada em `~/.config` ou `~/.cache`). Efeito colateral: o lsfg-vk (camada Vulkan implícita) passa a ler `rpcs3.AppImage.config/lsfg-vk/conf.toml` dentro do RPCS3; trocado por link simbólico para `~/.config/lsfg-vk/conf.toml`. Aviso `RLIMIT_MEMLOCK` (2 GiB) pendente de ajuste opcional.
- Dolphin 2609 instalado do repositório oficial (`dolphin-emu`). Dados portáteis em `/mnt/jogos-ssd/Emu/Dolphin/User` via opção `-u`: atalho do menu sobrescrito em `~/.local/share/applications/dolphin-emu.desktop` (o script `dolphin.sh` foi removido pelo dono: o atalho basta). Falta confirmar na primeira abertura. No Windows (`D:\Games\Emu\Dolphin-x64`) não há `portable.txt`: os dados de lá ficam em `Documentos\Dolphin Emulator` do usuário.

## 2026-12-05
- Pedido do dono: encolher C: em 100 GB, D: em 150 GB e E: em 150 GB. Medição no Windows: o limite é a $Mft nos três (C: 0 GB, D: 3,6 GB, E: 45,6 GB), apesar do espaço livre (C: 148,6, D: 202,6, E: 224,5 GB).
- Decisão do dono: mover a $Mft só no D: e no E:, **sem backup e com o risco aceito**. O C: fica como está.
- Ferramenta: GParted/
tfsresize no Manjaro (o manual documenta a realocação de dados e limita a um tamanho seguro quando não consegue). AOMEI e MiniTool descartados: as páginas oficiais não confirmam que encolhem além de arquivos imóveis. Roteiro temporário: ENCOLHER-NTFS.md.
- Softwares: AntiMicroX 3.6.2 instalado do repositório oficial (14/14 da lista), para usar o controle como mouse/teclado sem depender da Steam aberta. Controle detectado: "Microsoft X-Box One S pad". Em teste pelo dono.
- AntiMicroX testado com sucesso pelo dono (controle Xbox One S): modo mouse/teclado e modo joystick alternados pelo botão central.
- ENCOLHER-NTFS, D: simulação concluída sem alterar nada: mínimo possível 672.802 MB, alvo −150 GiB (729.325 MB) viável, 119 GB a realocar, teste `ntfsresize --no-action` ok, NTFS consistente. Instalados `gparted` e `ntfsprogs` (o `ntfsresize` saiu do `ntfs-3g`; roteiro corrigido). O D: ficou desmontado.
- Estimativa (só leitura) para o C:, a pedido do dono, sem mudar a decisão de deixá-lo como está: `/dev/sdb3` 419.870 MB, em uso 254.920 MB (60,7%), mínimo possível 254.920 MB; alvo −100 GiB (312.495 MB) viável, 43.643 MB a realocar, `--no-action` ok. Riscos específicos: disco do Windows e provável perda dos pontos de restauração; o espaço iria para o btrfs `/`.
- D: encolhido em 150 GiB pelo Manjaro (script com `ntfsresize` + `sfdisk`, rodando como serviço `encolher-d` com suspensão bloqueada): 08:45–09:18, 119 GB realocados, `ntfsresize` ok, partição 2 com 679,24 GiB, 150,00 GiB livres antes da LVM `vg-ssd`. Falta validar no Windows (verificação de disco no boot, `Repair-Volume -Scan`). Backup da tabela GPT e log em `~`.
- AntiMicroX: o dono configurou a alternância entre modo mouse e modo joystick pelo gatilho direito (descartada a combinação L1+L2+R1+R2, que exigiria um programa auxiliar).
- D: validado no Windows: o boot não rodou a verificação agendada e o exame online pediu correção offline (`NeedOfflineScanAndFix`, esperado após o `ntfsresize`). `chkdsk D: /f /x` (sem reiniciar, em paralelo a uma tarefa do Windows no C:): "Não há problemas no sistema de arquivos", 9,7 s. Depois: marca de sujo desligada, `Repair-Volume -Scan` = NoErrorsFound, 679,24 GB com 52,6 GB livres, 150,00 GB não alocados no disco 2. Próximo: dar os 150 GiB ao `vg-ssd` (ENCOLHER-NTFS, passo 5).
- Jogos SSD expandido de 65 para 215 GiB (`/mnt/jogos-ssd`: 212G, 208G livres): nova partição `sdc4` (150 GiB, Linux LVM, nome `vg-ssd-2`) → PV em `vg-ssd` → `lvextend -r` com o ext4 montado. Feito via `pkexec`. O `sfdisk` avisou que a releitura falhou (disco em uso) e o `partx --add` deu erro, mas o kernel já tinha registrado o `sdc4` com início/tamanho corretos. Backup da GPT antes: `cache/backup-gpt-sdc-antes-expandir-jogos-ssd-20261205.sfdisk`. Falta o E: (ENCOLHER-NTFS).
- ENCOLHER-NTFS, E: simulação concluída sem alterar nada (`/dev/sda2`): em uso 1.651.908 MB (87,3%), mínimo possível 1.651.908 MB, alvo −150 GiB (3.382.706.176 setores, 1.731.946 MB) viável, 128 GB a realocar, `ntfsresize --no-action` ok. O E: ficou desmontado. Aguardando o "ok" do dono para o encolhimento real.
- E: encolhimento real iniciado às 10:36:09 (serviço `encolher-e` com suspensão/desligamento bloqueados; `scripts/linux/encolher-ntfs/encolher-e.sh`), acompanhado pelo monitor em http://127.0.0.1:8765. Backup da GPT antes: `cache/backup-gpt-sda-antes-encolher-e-20261205.sfdisk`. Log: `cache/encolher-e-20261205.log`.
- Pasta `cache/` criada no repositório (fora do git, pelo `.gitignore`) para logs e backups gerados no PC. Movidos para lá, a pedido do dono, os 5 que estavam em `~`: backups da GPT de 02/12 (sda e sdc), do encolhimento do D:, da expansão do Jogos SSD e o log do D:. Os 3 do E: ficam em `~` até o fim do encolhimento (o script em execução não pode ser editado).
- E: encolhido em 150 GiB: 10:36–11:18 (42 min), 128 GB realocados, `ntfsresize` ok, `sda2` com 1613,00 GiB e 150,00 GiB livres antes da LVM `vg-hdd`. Os 3 arquivos do E: movidos para `cache/`; script e monitor passam a gravar/ler lá. Monitor desligado. Falta validar no Windows (passo 4).
- AntiMicroX inicia com a sessão: `~/.config/autostart/antimicrox.desktop` com `antimicrox --tray --hidden` (5 s de atraso), ícone na bandeja pela extensão AppIndicator. Carrega sozinho o último perfil do controle Xbox (`~/Documentos/antimicrox/desktop-control.gamecontroller.amgp`, `AutoOpenLastProfile=1`).
- E: validado no Windows: estava sujo e com `NeedOfflineScanAndFix` (esperado após o `ntfsresize`). `chkdsk E: /f /x` (sem reiniciar): "Não há problemas no sistema de arquivos", 59,6 s, 0 KB em setores defeituosos. Depois: marca de sujo desligada, `Repair-Volume -Scan` = NoErrorsFound, Healthy, 1613,00 GiB com 80,0 GB livres, 150,00 GiB não alocados no disco 0 antes da LVM `vg-hdd`. Próximo: dar os 150 GiB ao `vg-hdd` (ENCOLHER-NTFS, passo 5).
- Jogos HDD expandido de 100 para 250 GiB (`/mnt/jogos-hdd`: 246G, 155G livres; antes 94% em uso): nova partição `sda4` (150 GiB, Linux LVM, nome `vg-hdd-2`) → PV em `vg-hdd` → `lvextend -r` com o ext4 montado. Feito via `pkexec`, com o mesmo aviso de releitura do `sfdisk` do SSD (o kernel registrou o `sda4` certo). Backup da GPT antes e log em `cache/`. Inventário regenerado. ENCOLHER-NTFS concluído.
- Skills do projeto em `.claude/skills/`: `retrair-windows-expandir-linux` (ciclo completo, um conjunto por vez: E → Jogos HDD, D → Jogos SSD, C → sistema por último; scripts `retrair-ntfs.sh` e `expandir-linux.sh` acham o disco pelo serial e a lacuna pela posição no disco) e `monitor-progresso` (página de acompanhamento para processos de CLI de mais de 10 s, com intervalo de 300 ms a 5 s, padrão 1 s, aberta no Simple Browser do VS Code pela extensão local `sanderson.navegador-integrado`, instalada a partir de um .vsix gerado sem npm). Testado: simulação só leitura do conjunto E com 1 GiB (ok, 23 s, E: remontado). Removidos o ENCOLHER-NTFS.md e `scripts/linux/encolher-ntfs/`, substituídos pelas skills.
