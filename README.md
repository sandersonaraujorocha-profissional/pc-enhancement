# pc-enhancement

Dual boot **Windows + Manjaro GNOME** numa máquina de jogos, com migração gradual. O Linux começa com 50 GB e cresce à medida que o Windows encolhe, sem backup completo e sem mover dados.

## Estado atual
- **Fase:** 1, pós-instalação. Dual boot funcionando: o GRUB lista Manjaro e Windows e os dois iniciam (confirmado em 2026-12-01).
- **Agora:** pós-instalação do [guia, passo 22 em diante](docs/02-guia-instalacao.md#pós-instalação).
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
- `scripts/linux/heroic/letras.py` + `config/systemd-user/heroic-letras.service`: vigia que deixa nos prefixos do Heroic só C:, D: e E:; `antes-do-jogo.sh` aplica o mesmo antes de cada jogo.
- `scripts/linux/heroic/atalhos.py` + `config/systemd-user/heroic-atalhos.{path,service}`: atalhos no menu para os jogos sideload do Heroic (instalar com `systemctl --user link` + `enable --now heroic-atalhos.path`).

## Skills (`.claude/skills/`)
- `retrair-windows-expandir-linux`: ciclo completo para um conjunto por vez — Windows E → Jogos HDD, Windows D → Jogos SSD, Windows C → sistema (sempre por último). Estado no `RETRAIR-<X>.md` enquanto estiver em andamento.
- `monitor-progresso`: página de acompanhamento (navegador integrado do VS Code) para qualquer processo de CLI de mais de 10 s.

## Pasta `cache/`
Logs e backups gerados no PC (tabelas de partição, logs de operações). Fica fora do git. Os backups `backup-gpt-*` são a forma de recuperar uma tabela de partições: não apagar enquanto houver mudanças de disco em andamento.

## Modo de trabalho
Cada passo segue o ciclo **checar → explicar e confirmar → executar → conferir → registrar** (pendências, diário, commit e push). Processos de mais de 10 s sem interface rodam com a skill `monitor-progresso`.
Commit e push das alterações no repositório são feitos sem pedir ok (autorizado pelo dono em 2026-12-02). Ações destrutivas continuam exigindo "ok" (regra 5).
