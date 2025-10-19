#!/usr/bin/env python
from http.server import BaseHTTPRequestHandler, HTTPServer
import json

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path.startswith('/api') or self.path == '/':
            self.send_response(200)
            self.send_header('Content-Type','application/json; charset=utf-8')
            self.end_headers()
            import os
            data_path = os.path.join(os.path.dirname(__file__), '..', '.data', 'shared.json')
            data_path = os.path.normpath(data_path)
            with open(data_path,'rb') as f:
                self.wfile.write(f.read())
        else:
            self.send_response(404)
            self.end_headers()

if __name__ == '__main__':
    server = HTTPServer(('127.0.0.1', 5000), Handler)
    print('Python API running on http://127.0.0.1:5000')
    server.serve_forever()
