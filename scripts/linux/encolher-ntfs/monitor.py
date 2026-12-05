#!/usr/bin/env python3
"""Monitor do encolhimento NTFS: lê a saída bruta do script e serve /status (JSON) e a página.

Uso (como usuário comum, não precisa de root):
    python3 -I monitor.py /home/sanderson/git/pc-enhancement/cache/encolher-e-20261205.progresso [porta]
Depois abrir http://127.0.0.1:8765. Só escuta em 127.0.0.1. Não altera nada no disco.
"""
import json
import os
import re
import sys
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

RAW = Path(sys.argv[1]) if len(sys.argv) > 1 else Path("/home/sanderson/git/pc-enhancement/cache/encolher-e-20261205.progresso")
PORTA = int(sys.argv[2]) if len(sys.argv) > 2 else 8765
HTML = Path(__file__).with_name("monitor.html")

PCT = re.compile(r"(\d+[.,]\d+) percent completed")
FASES = {  # texto do ntfsresize -> nome mostrado
    "Checking filesystem consistency": "Verificando a consistência do NTFS",
    "Accounting clusters": "Contando clusters",
    "Collecting resizing constraints": "Calculando restrições",
    "Schedule chkdsk": "Agendando chkdsk",
    "Resetting $LogFile": "Zerando o $LogFile",
    "Relocating needed data": "Realocando dados",
    "Updating $BadClust": "Atualizando metadados",
    "Updating $Bitmap": "Atualizando metadados",
    "Updating Boot record": "Atualizando metadados",
    "Syncing device": "Gravando no disco (sync)",
}
# Etapas do checklist: (id, nome, gatilho que marca o INÍCIO da etapa)
ETAPAS = [
    ("conf", "Conferências", "== 0."),
    ("backup", "Backup da tabela GPT", "== 1."),
    ("check", "Verificar consistência do NTFS", "Checking filesystem consistency"),
    ("reloc", "Realocar dados (fase longa)", "Relocating needed data"),
    ("meta", "Atualizar metadados do NTFS", "Updating $BadClust"),
    ("part", "Reduzir a partição", "== 3."),
    ("final", "Conferência final", "== 4."),
    ("fim", "Concluído", "== fim"),
]


class Estado:
    def __init__(self):
        self.pos = 0
        self.resto = ""
        self.inicio = None
        self.etapa = -1
        self.fase = None
        self.pct = None
        self.amostras = []  # (tempo, pct) da fase atual
        self.linhas = []
        self.erro = None
        self.rc = None

    def ler(self):
        try:
            tam = RAW.stat().st_size
        except FileNotFoundError:
            return
        if tam < self.pos:  # arquivo recriado
            self.__init__()
        with RAW.open("rb") as f:
            f.seek(self.pos)
            novo = f.read()
            self.pos = f.tell()
        if not novo:
            return
        pedacos = re.split(r"[\r\n]", self.resto + novo.decode("utf-8", "replace"))
        self.resto = pedacos.pop()
        agora = time.time()
        for p in pedacos:
            self._linha(p.strip(), agora)
        m = PCT.search(self.resto)  # progresso ainda sem \r final
        if m:
            self._pct(float(m.group(1).replace(",", ".")), agora)

    def _pct(self, v, agora):
        self.pct = v
        if not self.amostras or self.amostras[-1][1] != v:
            self.amostras.append((agora, v))
            self.amostras = [a for a in self.amostras if agora - a[0] <= 120] or [(agora, v)]

    def _linha(self, l, agora):
        if not l:
            return
        m = PCT.search(l)
        if m:
            self._pct(float(m.group(1).replace(",", ".")), agora)
            return
        self.linhas = (self.linhas + [l])[-14:]
        if l.startswith("== início"):
            self.inicio = l[len("== início"):].strip()
        for i, (_, _, gat) in enumerate(ETAPAS):
            if l.startswith(gat) and i > self.etapa:
                self.etapa = i
        for gat, nome in FASES.items():
            if l.startswith(gat):
                if nome != self.fase:
                    self.fase, self.pct, self.amostras = nome, None, []
        if l.startswith("== ") and not l.startswith("== fim") and self.etapa >= 5:
            self.fase, self.pct = None, None
        m = re.search(r"terminou com código (\d+)", l)
        if m:
            self.rc = int(m.group(1))
        if l.startswith("ERRO") or l.startswith("ERROR"):
            self.erro = l

    def status(self):
        self.ler()
        taxa = eta = None
        if len(self.amostras) >= 2:
            (t0, p0), (t1, p1) = self.amostras[0], self.amostras[-1]
            if t1 > t0 and p1 > p0:
                taxa = (p1 - p0) / (t1 - t0) * 60  # % por minuto
                eta = (100 - p1) / (taxa / 60)
        try:
            idade = time.time() - RAW.stat().st_mtime
        except FileNotFoundError:
            idade = None
        return {
            "arquivo": str(RAW),
            "existe": idade is not None,
            "idade_s": idade,
            "inicio": self.inicio,
            "etapa": self.etapa,
            "etapas": [n for _, n, _ in ETAPAS],
            "fase": self.fase,
            "pct": self.pct,
            "taxa_pct_min": taxa,
            "eta_s": eta,
            "fim": self.etapa == len(ETAPAS) - 1,
            "erro": self.erro or (f"ntfsresize terminou com código {self.rc}" if self.rc not in (None, 0) else None),
            "linhas": self.linhas,
        }


ESTADO = Estado()


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path.startswith("/status"):
            corpo, tipo = json.dumps(ESTADO.status()).encode(), "application/json"
        elif self.path in ("/", "/index.html"):
            corpo, tipo = HTML.read_bytes(), "text/html; charset=utf-8"
        else:
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Type", tipo)
        self.send_header("Cache-Control", "no-store")
        self.send_header("Access-Control-Allow-Origin", "*")  # página aberta como arquivo (file://)
        self.end_headers()
        self.wfile.write(corpo)

    def log_message(self, *a):
        pass


if __name__ == "__main__":
    print(f"Monitor em http://127.0.0.1:{PORTA}  (lendo {RAW})", flush=True)
    ThreadingHTTPServer(("127.0.0.1", PORTA), Handler).serve_forever()
