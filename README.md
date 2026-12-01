# pc-enhancement

Dual boot **Windows + Manjaro GNOME** numa máquina de jogos, com migração gradual. O Linux começa com 50 GB e cresce à medida que o Windows encolhe, sem backup completo e sem mover dados.

## Estado atual
- **Fase:** 1, instalação. O Windows está pronto (C: encolhido em 55 GB, 65 GB livres no SSD 960 e 100 GB no HDD). Próximo: instalar seguindo o [guia, passos 9–20](docs/02-guia-instalacao.md) e depois o pós-instalação (passo 21 em diante).
- **Agora:** gerar o menu do GRUB pelo live ([REPARO-GRUB.md](REPARO-GRUB.md)). Depois, [PRIMEIRO-BOOT.md](PRIMEIRO-BOOT.md) a partir do passo 2.
- **O que falta:** [docs/pendencias.md](docs/pendencias.md)
- **Histórico:** [docs/diario.md](docs/diario.md)

## Regras
1. Um pool por disco físico.
2. Qualquer operação com risco de corromper uma partição NTFS só acontece com autorização explícita do dono.
3. Proibido overclock de qualquer hardware. Ferramentas de hardware só para monitorar.
4. Downloads nunca é apagado.
5. Ações destrutivas só com "ok" explícito.

## Índice
| Doc | Conteúdo |
|---|---|
| [01-plano-geral](docs/01-plano-geral.md) | Discos, layout e formatos |
| [02-guia-instalacao](docs/02-guia-instalacao.md) | Checklist da instalação |
| [03-ciclo-de-expansao](docs/03-ciclo-de-expansao.md) | Checklist de cada rodada |
| [04-manutencao](docs/04-manutencao.md) | Rotina de manutenção |
| [05-softwares](docs/05-softwares.md) | Equivalentes Windows → Linux |
| [06-hardware](docs/06-hardware.md) | Hardware e impactos |
| [futuro-overlay](docs/futuro-overlay.md) | Tarefa futura: overlay de ações |
| [inventario-discos](docs/inventario-discos.md) | Layout atual dos discos (gerado) |

## Scripts
- `scripts/windows/inventario-discos.ps1`: gera `docs/inventario-discos.md` no Windows.
- `scripts/linux/inventario-discos.sh`: gera o mesmo inventário no Linux.

## Modo de trabalho
Cada passo segue o ciclo **checar → explicar e confirmar → executar → conferir → registrar** (pendências, diário, commit e push).
