#!/bin/bash
set -e

# Start SSH daemon
/usr/sbin/sshd -D -e &

# Start HTTP health check server on Render's $PORT
PORT=${PORT:-8080}
echo "[*] SSH started, HTTP health on port $PORT"

python3 -c "
import http.server, os
class H(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b'OK')
    def log_message(self, *a): pass
http.server.HTTPServer(('0.0.0.0', int(os.environ.get('PORT', 8080))), H).serve_forever()
"
