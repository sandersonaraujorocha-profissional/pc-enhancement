# RETRAIR-{CONJ}: Windows {CONJ}: −{GIB} GiB → {DESTINO}

> Arquivo temporário da skill `retrair-windows-expandir-linux`. Enquanto existir, nenhum outro conjunto pode começar. Apagado no fim (fase 5).

## Estado
- [ ] 1. Simulação ok e "ok" do dono ({DATA})
- [ ] 2. Retraído no Linux
- [ ] 3. Validado no Windows
- [ ] 4. Linux expandido
- [ ] 5. Registrado (inventário, diário, guia)

## Linux
(resultados da simulação e da retração: setores, tempo, logs e backups em `cache/`)

## Para a sessão do Windows (fase 3)
1. Reiniciar no Windows. Se aparecer verificação de disco, **deixar terminar**.
2. PowerShell como administrador:
   ```powershell
   Repair-Volume -DriveLetter {CONJ} -Scan
   ```
   Se o resultado for `NeedOfflineScanAndFix` (esperado depois do `ntfsresize`): {CHKDSK}
3. Depois: `fsutil dirty query {CONJ}:` (deve dizer que **não** está sujo), `Repair-Volume -DriveLetter {CONJ} -Scan` = `NoErrorsFound`, e conferir no Gerenciamento de Disco os {GIB} GiB não alocados.
{EXTRA_C}
4. Anotar o resultado aqui embaixo, marcar a fase 3, registrar no diário, commit e push.

### Resultado no Windows
(preencher)
