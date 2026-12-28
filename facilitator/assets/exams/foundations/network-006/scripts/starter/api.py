from http.server import BaseHTTPRequestHandler, HTTPServer

class API(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200 if self.path == "/health" else 404)
        self.end_headers()
        self.wfile.write(b"ready" if self.path == "/health" else b"missing")
    def do_POST(self):
        self.send_response(201 if self.path == "/orders" else 404)
        self.end_headers()
        self.wfile.write(b"created")

HTTPServer(("127.0.0.1",9000),API).serve_forever()
