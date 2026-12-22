"""Servidor HTTP de las misiones de red. Solo escucha en 127.0.0.1.

Uso: python3 servidor.py NOMBRE BASE [PUERTO]
Lee BASE.json y escribe en BASE.puerto el puerto en el que escucha.
"""
import http.server
import json
import os
import socketserver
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
        for nombre, valor in DATOS.get("cabeceras", {}).get(urlsplit(self.path).path, {}).items():
            self.send_header(nombre, valor)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(cuerpo)

    def do_GET(self):
        url = urlsplit(self.path)
        if url.path == "/estado":
            if self.headers.get("X-Clave") != DATOS["clave"]:
                self.responder(401, "Falta la cabecera X-Clave correcta\n")
            else:
                self.responder(200, json.dumps({"estado": "ok", "ficha": DATOS["ficha"]}) + "\n", "application/json")
        elif url.path in ("/pedidos", "/mareas"):
            pagina = parse_qs(url.query).get("pagina", ["1"])[0]
            self.responder(200, DATOS["paginas"].get(pagina, ""), "text/csv")
        elif url.path in DATOS["rutas"]:
            self.responder(DATOS["rutas"][url.path], "ruta " + url.path + "\n")
        elif url.path in DATOS.get("textos", {}):
            self.responder(200, DATOS["textos"][url.path])
        elif url.path == "/puerta" and "pin" in DATOS:
            if parse_qs(url.query).get("pin") == [DATOS["pin"]]:
                self.responder(200, "La puerta se abre\n")
            else:
                self.responder(403, "PIN falso\n")
        else:
            self.responder(404, "No existe\n")

    do_HEAD = do_GET

    def do_POST(self):
        cuerpo = self.rfile.read(int(self.headers.get("Content-Length") or 0))
        if self.path != "/registro" and not (self.path == "/encender" and "final" in DATOS):
            self.responder(404, "No existe\n")
            return
        if self.headers.get_content_type() != "application/json":
            self.responder(415, "El Content-Type debe ser application/json\n")
            return
        try:
            datos = json.loads(cuerpo)
            usuario = None if self.path == "/encender" else datos["usuario"]
        except (ValueError, KeyError, TypeError):
            self.responder(400, "El JSON no es correcto\n")
            return
        if self.path == "/encender":
            if datos == DATOS["final"]:
                self.responder(200, "Faro encendido. codigo: " + DATOS["codigo"] + "\n")
            else:
                self.responder(400, "Los datos no son correctos\n")
        elif usuario != "ana":
            self.responder(400, "El usuario debe ser ana\n")
        else:
            self.responder(201, "codigo: " + DATOS["codigo"] + "\n")

    def log_message(self, *args):
        pass


class Servidor(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def server_bind(self):
        # El de HTTPServer busca el nombre del equipo por DNS, y en macOS puede tardar mucho.
        socketserver.TCPServer.server_bind(self)
        self.server_name, self.server_port = self.server_address[:2]

    def service_actions(self):
        # Si la partida ya no existe, el servidor tampoco.
        if not os.path.exists(base + ".json"):
            os._exit(0)


servidor = Servidor(("127.0.0.1", int(sys.argv[3])), Peticion)
with open(base + ".tmp", "w", encoding="utf-8") as f:
    f.write(str(servidor.server_address[1]))
os.replace(base + ".tmp", base + ".puerto")
servidor.serve_forever()
