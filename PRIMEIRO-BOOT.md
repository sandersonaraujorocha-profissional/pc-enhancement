# Primeiro boot do Manjaro

> Arquivo temporário. Será removido quando o dual boot estiver funcionando.

Situação: a entrada de firmware **"Manjaro"** foi criada pelo Windows (`bcdedit`) e está em primeiro na ordem de boot. Detalhes e como desfazer no [diário](docs/diario.md).

## 1. Reiniciar sem o pendrive
Ao ligar, você vai cair em um destes casos:

| Na tela | O que fazer |
|---|---|
| **Menu do GRUB** ou **login do Manjaro** | Funcionou. Siga para o passo 2. |
| **`grub rescue>`** ou outro erro | Reiniciar → **F11** → **Windows Boot Manager** → chamar o Claude no Windows |
| **Windows** | A placa descartou a entrada. Chamar o Claude no Windows. |

Para voltar ao Windows a qualquer momento: **F11 → Windows Boot Manager**.

## 2. Preparar o acesso ao GitHub
O repositório é privado. Crie um **token pessoal**:
1. No navegador: GitHub → foto → **Settings** → **Developer settings** → **Personal access tokens** → **Fine-grained tokens** → **Generate new token**.
2. Repository access: **Only select repositories** → `pc-enhancement`.
3. Permissions → Repository → **Contents: Read and write**.
4. Gerar e **copiar o token** (ele só aparece uma vez).

## 3. Instalar o Claude Code e clonar o projeto
No terminal do Manjaro:
```bash
curl -fsSL https://claude.ai/install.sh | bash
git clone https://github.com/sandersonaraujorocha-profissional/pc-enhancement.git
cd pc-enhancement
claude
```
- No `git clone`: usuário = seu login do GitHub, senha = **o token**.
- Se o comando `claude` não for encontrado, feche e abra o terminal de novo.

## 4. Primeira mensagem para o Claude
> Leia README.md, docs/pendencias.md e docs/diario.md. O GRUB funcionou pela entrada criada com o bcdedit. Continue no modo guiado:
> 1. `update-grub` com o `os-prober`, para o Windows aparecer no menu;
> 2. gerar uma chave SSH para o GitHub neste Linux;
> 3. remover PRIMEIRO-BOOT.md e REPARO-GRUB.md;
> 4. seguir o pós-instalação (guia, passo 21).
