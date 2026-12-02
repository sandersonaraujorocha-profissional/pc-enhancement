# Pendências

Regras:
- O número de cada item é fixo.
- Primeiro o que o Claude executa sozinho; no fim, o que depende da interação manual do dono. Dentro de cada grupo, a ordem segue as dependências.
- Item concluído vira `[X]` com a data.

## Concluídas
1. [X] Chave SSH com acesso ao GitHub. Concluída em 2026-11-28.
2. [X] Identidade do Git: `Sanderson Rocha` / `sanderson.araujo.rocha@gmail.com`. Concluída em 2026-11-28.
8. [X] Pendrive de 8 GB separado. Concluída em 2026-11-28.
9. [X] GPU: NVIDIA GTX 1650 + Radeon integrada (Ryzen 5 5600G). Concluída em 2026-11-28.
19. [X] Distro: Manjaro GNOME. Concluída em 2026-11-28.
6. [X] C: com ≥ 90 GB livres: o inventário mostra 140 GB. Concluída em 2026-11-28.
3. [X] BitLocker desligado em C: (totalmente descriptografado, sem protetores). Concluída em 2026-11-28.
4. [X] Secure Boot já desativado. Concluída em 2026-11-28.
5. [X] EFI: 35 MB usados, 61 MB livres. Concluída em 2026-11-28. (Na instalação o Calamares recusou essa EFI; o GRUB ficou numa EFI nova de 1 GB.)
10. [X] Relógio: Windows em UTC (`RealTimeIsUniversal=1`) e serviço W32Time automático (NTP.br). Hora conferida depois do reinício. Concluída em 2026-11-28.
15. [X] SMART: os 3 discos saudáveis (480 GB com 75% de vida, 960 GB com 97%, HDD sem setores pendentes ou não corrigíveis). Concluída em 2026-11-28.
11. [X] Recovery: deixar 1 GB não alocado encostado nele, para crescer se uma atualização do Windows pedir. Concluída em 2026-11-28.
24. [X] D: e E: limpos e já encolhidos: 100 GB não alocados no HDD e 65 GB no SSD 960, reservados para o vg-hdd e o vg-ssd. Concluída em 2026-11-28.
16. [X] Live USB: vídeo NVIDIA 4K com escala, rede, som HDMI, Bluetooth (dongle + pareamento), controles Xbox (cabo) e DS4/DualSense (BT) validados no Gamepad Tester. Concluída em 2026-11-29.

## Claude executa
27. [ ] Mesclar o `/etc/default/grub.pacnew` (GRUB 2.16). Manter os valores atuais (menu visível, `os-prober` ligado, tema) e trazer só as opções novas `GRUB_DISABLE_BOOTNEXT` e `GRUB_BOOTNEXT_OMIT_INACTIVE`. Depois, `update-grub` e apagar o `.pacnew`.
26. [ ] **(Opcional)** Variáveis EFI no Linux. O kernel registra `efi: Error mapping PA …` no boot, o `efivarfs` não é montado e o `efibootmgr` responde "EFI variables are not supported". Consequências: o Linux não consegue criar nem alterar entradas de boot (por isso o instalador falhou e a entrada "Manjaro" foi feita pelo `bcdedit` no Windows), e o hook `98-install-grub` do pacman termina com erro a cada atualização do GRUB (os arquivos são copiados mesmo assim). Contorno atual: manter as entradas pelo Windows. Investigar atualização da BIOS ou parâmetro do kernel.
20. [ ] Instalar e validar os softwares essenciais, incluindo o acesso remoto: RustDesk externo com prompt de admin, Sunshine e GNOME Remote Desktop na LAN. Depende de 17.

## Dependem da interação manual do dono
17. [ ] Marcar no [doc 05](05-softwares.md) o que é essencial e o que é desejável.
13. [ ] Antes de desinstalar um jogo no Windows: conferir ProtonDB e anti-cheat e testar no Linux (jogos da Steam são baixados de novo na biblioteca Linux). Feito jogo a jogo.
12. [ ] Escolher a ordem dos jogos a sair de D: e E:. Depende de 13.
7. [ ] Copiar saves locais e documentos para a nuvem ou um pendrive.
18. [ ] **(Opcional, folga extra para o Windows)** Limpar C: (tabela abaixo). Os níveis A e B estão autorizados. O nível C depende de 7.
23. [ ] **(Facultativa)** Pacote de saves dos emuladores, do Windows para o Linux ([guia, passos 29–31](02-guia-instalacao.md)). Depende de 20.
21. [ ] Configurar o modo jogo/desktop pelo controle. Depende de 20.
22. [ ] Overlay ([futuro-overlay](futuro-overlay.md)). Depende de 21.
29. [ ] Validar controles e Bluetooth no sistema instalado (a 16 validou só no live): parear DS4/DualSense, testar o Xbox por cabo e os genéricos, conferir no Gamepad Tester e num jogo pela Steam.
25. [ ] **(Opcional)** Melhorar a estabilidade do Bluetooth e dos receptores 2,4 GHz. Depende da instalação. Detalhes em [06-hardware](06-hardware.md#instabilidade-24-ghz).
    - **Requisito:** o Bluetooth precisa funcionar, mesmo que não no melhor estado. O funcionamento básico é validado na pendência 16.
    - **Testes, à mesma distância de 3 a 5 m:**
      1. Wi-Fi 2,4 GHz do modem desligado por alguns minutos.
      2. Dois controles com e sem a caixa de som tocando.
      3. Dongles afastados um do outro (extensor USB 2.0).
    - **Correções, em ordem:**
      1. Áudio fora do Bluetooth enquanto joga (P2 ou HDMI da TV).
      2. Afastar o modem do PC 1 a 2 m. No 2,4 GHz, canal 1 ou 11 e largura de 20 MHz; aparelhos no 5 GHz quando possível.
      3. Extensor USB 2.0 para afastar os dongles entre si e do PC.
      4. Placa PCIe Intel AX210/AX200 com antenas externas.
      5. Só no Linux: um segundo adaptador para separar controles e áudio.

## Portão para encolher C:
**Liberado em 2026-11-29**: 3, 5, 6, 11, 15 e 16 concluídas.

## Limpeza de C: (medida em 2026-11-28)
| Nível | Item | GB |
|---|---|---|
| A – Claude executa | Caches de shader NVIDIA/DirectX, CrashDumps, temp | 18,8 |
| B – Claude executa, com o Chrome fechado | Modelo de IA local do Chrome e do Chrome Beta (política HKCU `GenAILocalFoundationalModelSettings=1` + apagar `OptGuideOnDeviceModel`) | ~8 |
| C – juntos | Docker `docker_data.vhdx` (conferir os volumes antes) e `powercfg /h off` | 13,6 |
