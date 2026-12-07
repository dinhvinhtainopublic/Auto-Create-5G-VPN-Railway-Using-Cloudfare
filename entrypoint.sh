#!/bin/sh
set -e

./xray run -config config.json > /tmp/xray.log 2>&1 &

sleep 2

cloudflared tunnel --no-autoupdate --url http://localhost:8080 > /tmp/cloudflared.log 2>&1 &
CF_PID=$!

URL=""
for i in $(seq 1 30); do
  URL=$(grep -oE 'https://[A-Za-z0-9.-]*\.trycloudflare\.com' /tmp/cloudflared.log | head -n1 || true)
  if [ -n "$URL" ]; then
    break
  fi
  sleep 1
done

if [ -z "$URL" ]; then
  echo "[error] Khong lay duoc link Cloudflare, xem log day du:"
  cat /tmp/cloudflared.log
  wait "$CF_PID"
  exit 1
fi

DOMAIN=$(echo "$URL" | sed 's#https://##')
echo "$DOMAIN"

wait "$CF_PID"
