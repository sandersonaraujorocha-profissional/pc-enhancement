#!/usr/bin/env python3
"""Letras de unidade dos prefixos do Heroic: só C: e o que estiver dentro das pastas de jogos.

- Cria D: → /mnt/jogos-ssd/Games/PC e E: → /mnt/jogos-hdd/Games/PC.
- Mantém C: e letras cujo destino está dentro dessas pastas (ex.: S: do Proton apontando para o jogo).
- Remove as outras (Z: = /, W: = /mnt, X: = pasta pessoal, S: = raiz do disco...).
- Jogo fora das pastas: não mexe (o jogo não abriria) e avisa no log.
- Jogo já rodando sem D:/E: (o caminho dele passa por outra letra): só cria D:/E:; limpa na próxima vez.

Modos:
  letras.py --vigiar              serviço do usuário heroic-letras: confere a cada 1 s os prefixos cujo
                                  dosdevices mudou (pega a criação do prefixo e o Proton recriando letras)
  letras.py --prefixo P --exe E   uma vez (usado pelo script antes-do-jogo do Heroic)
Log: ~/.local/state/Heroic/logs/letras.log
"""
import json
import os
import sys
import time
from datetime import datetime
from pathlib import Path

MAPA = {"d:": "/mnt/jogos-ssd/Games/PC", "e:": "/mnt/jogos-hdd/Games/PC"}
H = Path.home()
CFG = H / ".config/heroic"
LOG = H / ".local/state/Heroic/logs/letras.log"


def log(msg):
    LOG.parent.mkdir(parents=True, exist_ok=True)
    linha = f"{datetime.now():%F %T} {msg}"
    print(linha, flush=True)
    with LOG.open("a") as f:
        f.write(linha + "\n")


def dentro(caminho):
    c = os.path.realpath(caminho)
    return any(c == r or c.startswith(r + "/") for r in MAPA.values())


def rodando(exe):
    nome = os.path.basename(exe).lower()
    for p in Path("/proc").iterdir():
        if p.name.isdigit():
            try:
                cmd = (p / "cmdline").read_bytes().replace(b"\0", b" ").decode("utf-8", "replace").lower()
            except OSError:
                continue
            if nome in cmd and "letras.py" not in cmd:
                return True
    return False


def proteger(prefixo, exe, titulo="?"):
    if not dentro(exe):
        return f"AVISO [{titulo}]: {exe} fora de {list(MAPA.values())}: letras mantidas"
    mudou = []
    for dd in {os.path.realpath(d) for d in (f"{prefixo}/dosdevices", f"{prefixo}/pfx/dosdevices") if os.path.isdir(d)}:
        tinha_mapa = all(os.path.islink(f"{dd}/{l}") for l in MAPA)
        for l, alvo in MAPA.items():
            link = f"{dd}/{l}"
            if os.path.isdir(alvo) and not (os.path.islink(link) and os.readlink(link) == alvo):
                if os.path.lexists(link):
                    os.remove(link)
                os.symlink(alvo, link)
                mudou.append(f"+{l}")
        if not tinha_mapa and rodando(exe):
            return f"[{titulo}] jogo rodando sem D:/E:: só criei D:/E:; limpeza no próximo início (ou quando fechar)"
        for e in os.listdir(dd):
            if len(e) == 2 and e[1] == ":" and e[0].isalpha() and e != "c:" and e not in MAPA:
                if os.path.islink(f"{dd}/{e}") and not dentro(f"{dd}/{e}"):
                    os.remove(f"{dd}/{e}")
                    mudou.append(f"-{e}")
    if mudou:
        return f"[{titulo}] {' '.join(mudou)} ({prefixo})"
    return None


def jogos():
    """prefixo → (exe, título), pela biblioteca sideload e pelas configs dos jogos."""
    try:
        lib = json.loads((CFG / "sideload_apps/library.json").read_text()).get("games", [])
    except (OSError, ValueError):
        return {}
    glob = {}
    try:
        glob = json.loads((CFG / "config.json").read_text()).get("defaultSettings", {})
    except (OSError, ValueError):
        pass
    r = {}
    for j in lib:
        exe = j.get("install", {}).get("executable")
        try:
            c = json.loads((CFG / f"GamesConfig/{j['app_name']}.json").read_text()).get(j["app_name"], {})
        except (OSError, ValueError):
            c = {}
        p = c.get("winePrefix") or glob.get("winePrefix")
        if exe and p:
            r[os.path.realpath(p)] = (exe, j.get("title", "?"))
    return r


def vigiar():
    vistos, adiados = {}, set()  # adiados: jogo rodava sem D:/E:; limpar só depois que fechar
    log("vigia iniciado")
    while True:
        for p, (exe, titulo) in jogos().items():
            dd = f"{p}/dosdevices"
            try:
                m = os.stat(dd).st_mtime_ns
            except OSError:
                continue
            if p in adiados:
                if rodando(exe):
                    continue
                adiados.discard(p)
                vistos.pop(p, None)
            if vistos.get(p) != m:
                try:
                    msg = proteger(p, exe, titulo)
                except OSError as e:
                    msg = f"ERRO [{titulo}]: {e}"
                if msg and "limpeza no próximo início" in msg:
                    adiados.add(p)
                if msg and (vistos.get(p) is not None or not msg.startswith("AVISO")):
                    log(msg)
                vistos[p] = os.stat(dd).st_mtime_ns
        time.sleep(1)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--vigiar"]:
        vigiar()
    elif len(a) >= 4 and a[0] == "--prefixo" and a[2] == "--exe":
        msg = proteger(os.path.realpath(a[1]), a[3], os.environ.get("HEROIC_GAME_TITLE", "?"))
        log(msg or f"[{os.environ.get('HEROIC_GAME_TITLE', '?')}] ok, nada a mudar")
    else:
        sys.exit(__doc__)
