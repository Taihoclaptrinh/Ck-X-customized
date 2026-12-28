from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
import time
class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path=="/hold":
            time.sleep(6)
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"checkout-ok\n")
ThreadingHTTPServer((open("bind").read().strip(),8080),Handler).serve_forever()
