#!/usr/bin/env python3
"""Run JS or Squirrel in the running game with the Live Console mod, print the result.

    live.py js 'Screens.WorldScreen.isVisible()'
    live.py sq '::World.Assets.getMoney()'
    echo 'foreach (b in ::World.getPlayerRoster().getAll()) ::logInfo(b.getName())' | live.py sq -

Serves one command on 127.0.0.1:7779 until the game's page polls it and posts the result back.
An expression's value is printed; Squirrel statements run as they are (`return x` for a value).
Exit code: 0 ok, 1 the code failed, 2 no answer from the game.
"""
import argparse, json, sys, time, uuid
from http.server import BaseHTTPRequestHandler, HTTPServer


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, body=b""):
        self.send_response(code)
        # The page's origin is coui://ui
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self._send(204)

    def do_GET(self):
        s = self.server
        if self.path != "/poll" or s.taken:
            return self._send(204)
        s.taken = True
        self._send(200, json.dumps(s.cmd).encode())

    def do_POST(self):
        s = self.server
        res = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
        if self.path == "/result" and res.get("id") == s.cmd["id"]:
            s.result = res
        self._send(204)

    def log_message(self, *args):
        pass


def bind(port, deadline):
    # Another live.py may hold the port for its command
    while True:
        try:
            return HTTPServer(("127.0.0.1", port), Handler)
        except OSError:
            if time.monotonic() > deadline:
                raise
            time.sleep(0.1)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("lang", choices=["js", "sq"])
    p.add_argument("code", help="the code, - for stdin")
    p.add_argument("--port", type=int, default=7779)
    p.add_argument("--timeout", type=float, default=30, help="seconds to wait for the game")
    a = p.parse_args()

    code = sys.stdin.read() if a.code == "-" else a.code
    deadline = time.monotonic() + a.timeout
    server = bind(a.port, deadline)
    server.cmd = {"id": uuid.uuid4().hex, "lang": a.lang, "code": code}
    server.taken = False
    server.result = None
    server.timeout = 0.2
    with server:
        while server.result is None and time.monotonic() < deadline:
            server.handle_request()

    res = server.result
    if res is None:
        why = "took the command but sent no result" if server.taken else "didn't poll: not running or no mod?"
        print(f"live.py: the game {why} ({a.timeout:g} s)", file=sys.stderr)
        sys.exit(2)
    if not res.get("ok"):
        print(res.get("error"), file=sys.stderr)
        sys.exit(1)
    print(res.get("value"))


if __name__ == "__main__":
    main()
