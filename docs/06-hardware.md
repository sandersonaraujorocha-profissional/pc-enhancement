# 06 – Hardware

| Item | Modelo | Impacto no Linux |
|---|---|---|
| CPU | AMD Ryzen 5 5600G (6C/12T, iGPU Radeon) | — |
| GPU | NVIDIA GeForce GTX 1650 4 GB | Driver proprietário via `mhwd`. NVENC sem AV1. |
| RAM | 16 GB (2× 8 GB Kingston, pentes diferentes, 2400 MHz) | — |
| Placa-mãe | AMD A320M, BIOS 5.17 | UEFI. Secure Boot desativado. |
| Rede | Realtek PCIe GbE (cabo) | Driver do kernel |
| Áudio | AMD HDA + NVIDIA HDA (HDMI) | — |
| Tela | TV LG 2022, HDMI, **3840×2160 @ 60 Hz** (máximo) | Escala de 150% ou 200%. Jogos em 1080p escalados. Sem 120 Hz nem VRR. HDR a validar. |
| Bluetooth | Dongle Realtek BT 5.0 (USB `2B89:8761`, RTL8761B) | `btusb` + firmware `rtl8761bu` (`linux-firmware`). Dual boot: parear de novo em cada sistema (decisão do usuário). `bt-dualboot` é opcional. |
| Controles | Xbox por cabo USB. DS4 e DualSense por Bluetooth. | Todos com drivers do kernel (`xpad`, `hid-playstation`/`hid-sony`). Sem `xone`/`xpadneo`. |
| Teclado/mouse | Receptor Logitech (USB `046D:C534`) | Nativo. `solaar` opcional. |
| Discos | Ver [01-plano-geral](01-plano-geral.md) | SMART em 2026-11-28: ver a tabela abaixo |

## Instabilidade 2,4 GHz
- **Sintoma:** controles com atraso e comandos perdidos a 3–5 m. Piora com 2 ou mais dispositivos no Bluetooth (2 controles, ou controle + caixa de som). Também afeta os receptores 2,4 GHz (teclado e controles).
- **Situação:**
  - O dongle Bluetooth (RTL8761B) e o receptor Logitech estão a ~5 cm um do outro, numa porta frontal/superior exposta, no controlador USB 3.10 do chipset (portas 10 e 11).
  - O modem Wi-Fi fica ao lado do PC.
  - A suspensão seletiva USB está desligada na tomada.
- **Suspeitas:**
  1. Wi-Fi 2,4 GHz do modem.
  2. Ocupação do rádio do dongle (áudio + controles) agravada por reenvios.
  3. Dongles próximos entre si.
  4. Ruído do USB 3.
- **Plano:** pendência 25 (opcional, pós-instalação).

## SMART (2026-11-28, CrystalDiskInfo)
| Disco | Saúde | Horas | Gravado | Nota |
|---|---|---|---|---|
| Kingston 480 GB | 75% | 21.151 | 62 TB (host) / 112 TB (NAND) | O mais gasto. Rever a cada 6 meses. |
| Kingston 960 GB | 97% | 6.154 | 17 TB | — |
| WD 2 TB (WD20EZAZ) | Saudável | 3.718 | — | **SMR**: lento em gravação longa contínua. Bom para biblioteca de jogos. |

## Regra
Proibido overclock de qualquer componente.
