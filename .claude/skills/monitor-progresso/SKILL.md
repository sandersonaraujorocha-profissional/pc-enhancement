---
name: monitor-progresso
description: Use sempre que for iniciar um processo de CLI que provavelmente demora mais de 10 s e não tem interface própria (ntfsresize, rsync, dd, cópias grandes, builds, downloads, pacman grande, scripts longos, inclusive via pkexec/systemd-run). Abre uma página de acompanhamento no navegador integrado do VS Code, com arquivos prontos, sem gerar HTML.
---

# monitor-progresso

Tudo já está pronto aqui: **não escreva HTML/JS**, só rode os dois comandos.

```bash
S=.claude/skills/monitor-progresso          # caminho relativo à raiz do repositório
bash $S/abrir.sh cache/<nome>.log [--intervalo 1000] [--pct REGEX]   # 1) monitor + navegador integrado
bash $S/executar.sh cache/<nome>.log -- <comando...>                 # 2) o processo
```

- Rode o `abrir.sh` **antes** (a página espera o log aparecer) e o processo em segundo plano (`run_in_background`) ou como serviço. Como root: `pkexec systemd-run --unit <nome> --collect bash $PWD/$S/executar.sh $PWD/cache/<nome>.log -- <comando>` (caminhos absolutos; o log fica com o dono do repositório).
- Logs: em `cache/` (fora do git) neste projeto; em outros, use o scratchpad da sessão.
- `--intervalo` em ms, 300–5000 (padrão 1000). Também dá para trocar na própria página (fica salvo).
- O percentual sai do último `NN%` ou `NN percent` da saída; passe `--pct` com um grupo capturando o número se o formato for outro. Sem percentual, a barra fica animada sem valor.
- O fim e o código de saída vêm da linha `== fim rc=N` do `executar.sh`. O monitor sai sozinho 10 min depois do fim. Fechar a página nunca interrompe o processo.
- O `executar.sh` não imprime a saída do comando, só a linha `== fim rc=N`. Para ler o resultado: `bash $S/resumo.sh cache/<nome>.log [linhas]` (últimas linhas, sem as de progresso).
- Para conferir sem abrir nada: `curl -s 127.0.0.1:<porta>/status`.

## Extensão do navegador integrado (uma vez por máquina)
O `abrir.sh` abre a página no Simple Browser do VS Code por meio da extensão local `sanderson.navegador-integrado`. Se ela não estiver instalada, ele usa o navegador padrão e avisa. Instalar:
```bash
python3 -I $S/navegador-integrado/empacotar.py cache/navegador-integrado.vsix && code --install-extension cache/navegador-integrado.vsix
```
Depois de instalar, pode ser preciso recarregar a janela do VS Code uma vez (Developer: Reload Window).
