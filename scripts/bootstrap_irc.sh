#!/usr/bin/env bash
set -euo pipefail

STACK_DIR="/opt/ircstack"
sudo mkdir -p "$STACK_DIR"
sudo chown -R "$USER":"$USER" "$STACK_DIR"

if [ ! -d "$STACK_DIR/.git" ]; then
  git clone --depth=1 "$1" "$STACK_DIR"
else
  cd "$STACK_DIR"
  git pull --rebase
fi

cd "$STACK_DIR"
cp -n .env.example .env || true

docker compose pull
docker compose up -d
docker compose ps
