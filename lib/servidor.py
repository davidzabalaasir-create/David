"""Servidor HTTP de las misiones de red. Solo escucha en 127.0.0.1.

Uso: python3 servidor.py NOMBRE BASE
Lee BASE.json y escribe en BASE.puerto el puerto libre que le toca.
"""
import http.server
import json
import os
import sys
from urllib.parse import parse_qs, urlsplit

base = sys.argv[2]
with open(base + ".json", encoding="utf-8") as f:
    DATOS = json.load(f)


class Peticion(http.server.BaseHTTPRequestHandler):
    def responder(self, codigo, texto="", tipo="text/plain"):
        cuerpo = texto.encode()
        self.send_response(codigo)
        self.send_header("Content-Type", tipo + "; charset=utf-8")
        self.send_header("Content-Length", str(len(cuerpo)))
        self.end_headers()
        self.wfile.write(cuerpo)

    def do_GET(self):
        url = urlsplit(self.path)
        if url.path == "/estado":
            if self.headers.get("X-Clave") != DATOS["clave"]:
                self.responder(401, "Falta la cabecera X-Clave correcta\n")
            else:
                self.responder(200, json.dumps({"estado": "ok", "ficha": DATOS["ficha"]}) + "\n", "application/json")
        elif url.path == "/pedidos":
            pagina = parse_qs(url.query).get("pagina", ["1"])[0]
            self.responder(200, DATOS["paginas"].get(pagina, ""), "text/csv")
        elif url.path in DATOS["rutas"]:
            self.responder(DATOS["rutas"][url.path], "ruta " + url.path + "\n")
        else:
            self.responder(404, "No existe\n")

    def do_POST(self):
        cuerpo = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        if self.path != "/registro":
            self.responder(404, "No existe\n")
            return
        if self.headers.get_content_type() != "application/json":
            self.responder(415, "El Content-Type debe ser application/json\n")
            return
        try:
            usuario = json.loads(cuerpo)["usuario"]
        except (ValueError, KeyError, TypeError):
            self.responder(400, "El JSON no es correcto\n")
            return
        if usuario != "ana":
            self.responder(400, "El usuario debe ser ana\n")
        else:
            self.responder(201, "codigo: " + DATOS["codigo"] + "\n")

    def log_message(self, *args):
        pass


class Servidor(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def service_actions(self):
        # Si la partida ya no existe, el servidor tampoco.
        if not os.path.exists(base + ".json"):
            os._exit(0)


servidor = Servidor(("127.0.0.1", 0), Peticion)
with open(base + ".tmp", "w", encoding="utf-8") as f:
    f.write(str(servidor.server_address[1]))
os.replace(base + ".tmp", base + ".puerto")
servidor.serve_forever()
