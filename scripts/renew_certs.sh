#!/usr/bin/env bash
set -euo pipefail
# Example cert renewal with certbot (standalone)
# Requires DNS A record for IRC_DOMAIN to point to this VM.

DOMAIN="${1:-irc.example.org}"
EMAIL="${2:-admin@example.org}"

sudo apt-get update && sudo apt-get install -y certbot
sudo systemctl stop docker || true

sudo certbot certonly --standalone -d "$DOMAIN" --agree-tos -m "$EMAIL" --non-interactive

sudo systemctl start docker || true

# Copy certs to repo-mounted path (adjust paths if needed)
SRC="/etc/letsencrypt/live/${DOMAIN}"
DST="/opt/ircstack/certs"
sudo mkdir -p "$DST"
sudo cp -f "$SRC/fullchain.pem" "$DST/fullchain.pem"
sudo cp -f "$SRC/privkey.pem" "$DST/privkey.pem"
sudo chown -R $USER:$USER "$DST"

cd /opt/ircstack && docker compose restart unrealircd
