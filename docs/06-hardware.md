# 06 – Hardware

| Item | Modelo | Impacto no Linux |
|---|---|---|
| CPU | AMD Ryzen 5 5600G (6C/12T, iGPU Radeon) | — |
| GPU | NVIDIA GeForce GTX 1650 4 GB | Driver proprietário via `mhwd`. NVENC sem AV1. |
| RAM | 16 GB (2× 8 GB Kingston, pentes diferentes, 2400 MHz) | — |
| Placa-mãe | AMD A320M, BIOS 5.17 | UEFI. Secure Boot a conferir. |
| Rede | Realtek PCIe GbE (cabo) | Driver do kernel |
| Áudio | AMD HDA + NVIDIA HDA (HDMI) | — |
| Tela | TV LG 2022, HDMI, **3840×2160 @ 60 Hz** (máximo) | Escala de 150% ou 200%. Jogos em 1080p escalados. Sem 120 Hz nem VRR. HDR a validar. |
| Controle | Xbox sem fio (adaptador) | `xone` |
| Discos | Ver [01-plano-geral](01-plano-geral.md) | SMART em 2026-11-28: ver a tabela abaixo |

## SMART (2026-11-28, CrystalDiskInfo)
| Disco | Saúde | Horas | Gravado | Nota |
|---|---|---|---|---|
| Kingston 480 GB | 75% | 21.151 | 62 TB (host) / 112 TB (NAND) | O mais gasto. Rever a cada 6 meses. |
| Kingston 960 GB | 97% | 6.154 | 17 TB | — |
| WD 2 TB (WD20EZAZ) | Saudável | 3.718 | — | **SMR**: lento em gravação longa contínua. Bom para biblioteca de jogos. |

## Regra
Proibido overclock de qualquer componente.
