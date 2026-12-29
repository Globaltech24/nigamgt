#!/usr/bin/python3
"""Preview only the packaged NGT page on this Mac."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from time import monotonic
from urllib.parse import urlsplit
import subprocess

ROOT = Path(__file__).resolve().parent
PAGE = (ROOT / "Website" / "index.html").read_bytes()

class PreviewHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        address = '127.0.0.1:%d' % self.server.server_port
        if self.headers.get("Host") != address:
            return self.send_error(403)
        if urlsplit(self.path).path not in ("/", "/index.html"):
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Type","text/html; charset=utf-8")
        self.send_header("Content-Length",str(len(PAGE)))
        self.send_header("Referrer-Policy", "strict-origin-when-cross-origin")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Cache-Control","no-store")
        self.end_headers()
        if self.command == "GET":
            self.wfile.write(PAGE)
    do_HEAD = do_GET
    def log_message(self,*args):
        pass

def main():
    with ThreadingHTTPServer(("127.0.0.1",0),PreviewHandler) as server:
        server.timeout = 1
        url = "http://127.0.0.1:%d/" % server.server_port
        print("Nigam Global Tech preview",url,flush=True)
        print("Select the Tanishq film in Our work or Cinematics. Playback requires the internet.")
        print("Press Control-C to stop. This preview closes automatically after 30 minutes.")
        subprocess.run(["/usr/bin/open",url],check=False)
        until = monotonic() + 1800
        try:
            while monotonic() < until:
                server.handle_request()
        except KeyboardInterrupt:
            pass

if __name__ == "__main__":
    main()

