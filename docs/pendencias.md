# Pendências

Regras:
- O número de cada item é fixo.
- A ordem segue as dependências: primeiro o que não depende de nada.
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
5. [X] EFI: 35 MB usados, 61 MB livres, suficiente para o GRUB (kernels em `/boot` no Btrfs). Concluída em 2026-11-28.
10. [X] Relógio: Windows em UTC (`RealTimeIsUniversal=1`) e serviço W32Time automático (NTP.br). Hora conferida depois do reinício. Concluída em 2026-11-28.
15. [X] SMART: os 3 discos saudáveis (480 GB com 75% de vida, 960 GB com 97%, HDD sem setores pendentes ou não corrigíveis). Concluída em 2026-11-28.
11. [X] Recovery: deixar 1 GB não alocado encostado nele, para crescer se uma atualização do Windows pedir. Concluída em 2026-11-28.

## Nível 0 – sem dependências
7. [ ] Copiar saves locais e documentos para a nuvem ou um pendrive.
13. [ ] Conferir a compatibilidade dos jogos (ProtonDB e anti-cheat).
17. [ ] Marcar no [doc 05](05-softwares.md) o que é essencial e o que é desejável.
16. [ ] Testar no live USB:
    - NVIDIA em 4K60 com escala de 200%
    - rede
    - som pelo HDMI
    - controles (Xbox sem fio, DS4/DualSense)
    - RustDesk externo com um prompt de admin
    - Sunshine e GNOME Remote Desktop na LAN

## Nível 1
18. [ ] **(Opcional, folga extra para o Windows)** Limpar C: (tabela abaixo). Os níveis A e B estão autorizados. O nível C depende de 7.
12. [ ] Escolher a ordem dos jogos a sair de D: e E:. Depende de 13.
24. [X] D: e E: limpos e já encolhidos: 100 GB não alocados no HDD e 65 GB no SSD 960, reservados para o vg-hdd e o vg-ssd. Concluída em 2026-11-28.

## Portão para encolher C:
Só falta a pendência **16** (3, 5, 6, 11 e 15 já estão).

## Depois da instalação
20. [ ] Instalar e validar os softwares essenciais. Depende de 17.
21. [ ] Configurar o modo jogo/desktop pelo controle. Depende de 20.
22. [ ] Overlay ([futuro-overlay](futuro-overlay.md)). Depende de 21.
23. [ ] **(Facultativa)** Pacote de saves dos emuladores, do Windows para o Linux ([guia, passo 9](02-guia-instalacao.md)). Depende de 20.

## Limpeza de C: (medida em 2026-11-28)
| Nível | Item | GB |
|---|---|---|
| A – Claude executa | Caches de shader NVIDIA/DirectX, CrashDumps, temp | 18,8 |
| B – Claude executa, com o Chrome fechado | Modelo de IA local do Chrome e do Chrome Beta (política HKCU `GenAILocalFoundationalModelSettings=1` + apagar `OptGuideOnDeviceModel`) | ~8 |
| C – juntos | Docker `docker_data.vhdx` (conferir os volumes antes) e `powercfg /h off` | 13,6 |
