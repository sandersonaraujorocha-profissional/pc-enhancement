#!/usr/bin/env python3
"""Monitor genérico de um log (gerado por executar.sh). Só lê; escuta só em 127.0.0.1.
Uso: python3 -I monitor.py LOG [--porta 8765] [--intervalo 1000] [--pct REGEX]
Serve / (monitor.html) e /status (JSON). Sai sozinho 10 min depois do fim do processo."""
import argparse, json, re, threading, time
from datetime import datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

ap = argparse.ArgumentParser()
ap.add_argument("log")
ap.add_argument("--porta", type=int, default=8765)
ap.add_argument("--intervalo", type=int, default=1000)
ap.add_argument("--pct", default=r"(\d{1,3}(?:[.,]\d+)?)\s*(?:%|percent)")
A = ap.parse_args()
A.intervalo = min(5000, max(300, A.intervalo))
LOG, PCT = Path(A.log), re.compile(A.pct)
HTML = Path(__file__).with_name("monitor.html").read_bytes()
FIM = re.compile(r"^== fim rc=(-?\d+) (.+)$")


def data(s):
    try:
        return datetime.strptime(s.strip()[:19], "%Y-%m-%d %H:%M:%S").timestamp()
    except ValueError:
        return None


class Estado:
    def __init__(self):
        self.pos, self.resto, self.linhas, self.amostras = 0, "", [], []
        self.pct = self.rc = self.t_ini = self.t_fim = None
        self.lock = threading.Lock()

    def ler(self):
        try:
            st = LOG.stat()
        except FileNotFoundError:
            return None
        if st.st_size < self.pos:  # log recriado
            self.__init__()
        with LOG.open("rb") as f:
            f.seek(self.pos)
            novo = f.read().decode("utf-8", "replace")
            self.pos = f.tell()
        if novo:
            agora = time.time()
            for m in PCT.finditer(novo):
                v = min(100.0, float(m.group(1).replace(",", ".")))
                if not self.amostras or self.amostras[-1][1] != v:
                    self.amostras = [a for a in self.amostras if agora - a[0] <= 120] + [(agora, v)]
                self.pct = v
            partes = (self.resto + novo).split("\n")
            self.resto = partes.pop()
            for l in partes:
                l = l.rstrip("\r").split("\r")[-1].rstrip()
                if l.startswith("== início"):
                    self.t_ini = data(l[len("== início"):])
                m = FIM.match(l)
                if m:
                    self.rc, self.t_fim = int(m.group(1)), data(m.group(2)) or agora
                if l:
                    self.linhas = (self.linhas + [l])[-15:]
        return st.st_mtime

    def status(self):
        with self.lock:
            mtime = self.ler()
        agora = time.time()
        eta = None
        if len(self.amostras) >= 2 and self.rc is None:
            (t0, p0), (t1, p1) = self.amostras[0], self.amostras[-1]
            if t1 > t0 and p1 > p0:
                eta = (100 - p1) / ((p1 - p0) / (t1 - t0))
        atual = self.resto.rstrip("\r").split("\r")[-1].strip()
        return {
            "nome": LOG.name, "existe": mtime is not None, "intervalo": A.intervalo,
            "pct": self.pct, "eta_s": eta,
            "decorrido_s": ((self.t_fim or agora) - self.t_ini) if self.t_ini else None,
            "sem_saida_s": None if mtime is None else agora - mtime,
            "linhas": self.linhas + ([atual] if atual else []),
            "fim": self.rc is not None, "rc": self.rc,
        }


E = Estado()


class H(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path.startswith("/status"):
            corpo, tipo = json.dumps(E.status()).encode(), "application/json"
        elif self.path == "/" or self.path.startswith("/?"):
            corpo, tipo = HTML, "text/html; charset=utf-8"
        else:
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Type", tipo)
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(corpo)

    def log_message(self, *a):
        pass


def vigia(srv):
    while True:
        time.sleep(5)
        with E.lock:
            E.ler()
        if E.t_fim and time.time() - E.t_fim > 600:
            srv.shutdown()
            return


srv = ThreadingHTTPServer(("127.0.0.1", A.porta), H)
threading.Thread(target=vigia, args=(srv,), daemon=True).start()
print(f"http://127.0.0.1:{A.porta}/  ({LOG})", flush=True)
srv.serve_forever()
