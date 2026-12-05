#!/usr/bin/env python3
"""Cria/remove atalhos no menu de aplicativos para os jogos adicionados à mão (sideload) no Heroic.

Contorna o bug do Heroic 2.22.4: ao adicionar um jogo, ele tenta criar o atalho antes de gravar o jogo
na biblioteca e falha em silêncio. Roda pelo serviço do usuário heroic-atalhos (vigia a biblioteca).
Atalhos: ~/.local/share/applications/heroic-sideload-<app_name>.desktop (só esses são gerenciados aqui).
Ícone: a capa do jogo, baixada uma vez para ~/.config/heroic/icons/.
"""
import json
import urllib.request
from pathlib import Path

H = Path.home()
LIB = H / ".config/heroic/sideload_apps/library.json"
APPS = H / ".local/share/applications"
ICONES = H / ".config/heroic/icons"


def icone(jogo):
    url = jogo.get("art_square") or jogo.get("art_cover") or ""
    if not url.startswith("https://"):
        return "heroic"
    destino = ICONES / f"{jogo['app_name']}{Path(url).suffix or '.jpg'}"
    if not destino.exists():
        try:
            ICONES.mkdir(parents=True, exist_ok=True)
            req = urllib.request.Request(url, headers={"User-Agent": "heroic-atalhos"})
            destino.write_bytes(urllib.request.urlopen(req, timeout=20).read())
        except Exception as e:
            print(f"ícone de {jogo['title']} não baixado: {e}")
            return "heroic"
    return str(destino)


def main():
    jogos = json.loads(LIB.read_text()).get("games", []) if LIB.exists() else []
    APPS.mkdir(parents=True, exist_ok=True)
    feitos = set()
    for j in jogos:
        if not j.get("is_installed", True) or j.get("install", {}).get("is_dlc"):
            continue
        nome = f"heroic-sideload-{j['app_name']}.desktop"
        feitos.add(nome)
        texto = (
            "[Desktop Entry]\n"
            f"Name={j['title']}\n"
            f"Exec=xdg-open heroic://launch?appName={j['app_name']}&runner=sideload\n"
            "Terminal=false\nType=Application\n"
            f"Icon={icone(j)}\n"
            "Categories=Game;\n"
        )
        arq = APPS / nome
        if not arq.exists() or arq.read_text() != texto:
            arq.write_text(texto)
            print(f"atalho: {j['title']}")
    for arq in APPS.glob("heroic-sideload-*.desktop"):
        if arq.name not in feitos:
            arq.unlink()
            print(f"atalho removido: {arq.name}")


main()
