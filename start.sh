#!/bin/bash
set -e

# Start SSH daemon
/usr/sbin/sshd -D -e &

# Start HTTP health check server on Render's $PORT (keeps service alive)
PORT=${PORT:-8080}
echo "[*] SSH started, HTTP health on port $PORT"

while true; do
  echo -e "HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: 7\r\n\r\nAlive!" | nc -l -p "$PORT" -q 1 2>/dev/null || true
done
