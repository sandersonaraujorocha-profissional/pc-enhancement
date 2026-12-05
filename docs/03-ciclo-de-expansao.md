# 03 – Ciclo de expansão

Repetir quantas vezes quiser, **um conjunto por vez**, com a skill [`retrair-windows-expandir-linux`](../.claude/skills/retrair-windows-expandir-linux/SKILL.md):

| Conjunto | Retrai | Expande |
|---|---|---|
| E | Windows E | Jogos HDD (`vg-hdd/jogos`) |
| D | Windows D | Jogos SSD (`vg-ssd/jogos`) |
| C | Windows C | sanderson-gaming-pc (btrfs `/`) — sempre por último, pode quebrar o Windows |

1. [ ] No Linux: garantir que o que sai do Windows já funciona no Linux. Jogos da Steam: baixar de novo pela biblioteca Linux. Outros arquivos: copiar do NTFS (montado só leitura). Só então, no Windows, desinstalar ou apagar a cópia do NTFS.
2. [ ] No Linux: simular e retrair a NTFS com `ntfsresize` (o Windows não retrai além da `$Mft`). Só com "ok" explícito.
3. [ ] No Windows: validar (`Repair-Volume -Scan`, `chkdsk X: /f /x`), conforme o `RETRAIR-<X>.md`.
4. [ ] No Linux: nova partição na lacuna → LVM (`pvcreate`, `vgextend`, `lvextend -r`) ou btrfs (`btrfs device add /`).
5. [ ] Conferir que o Windows continua iniciando.
6. [ ] Rodar o inventário (`scripts/linux/inventario-discos.sh`), registrar no [diário](diario.md), commit e push.
