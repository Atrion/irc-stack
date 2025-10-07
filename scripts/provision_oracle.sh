#!/usr/bin/env bash
set -euo pipefail

# Basic Oracle Cloud VM setup for Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg lsb-release ufw

# Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# Compose (plugin)
DOCKER_CONFIG=${DOCKER_CONFIG:-$HOME/.docker}
mkdir -p $DOCKER_CONFIG/cli-plugins
curl -SL https://github.com/docker/compose/releases/download/v2.29.7/docker-compose-linux-$(uname -m) -o $DOCKER_CONFIG/cli-plugins/docker-compose
chmod +x $DOCKER_CONFIG/cli-plugins/docker-compose

# Firewall
sudo ufw allow 22/tcp
sudo ufw allow 6667/tcp
sudo ufw allow 6697/tcp
echo "y" | sudo ufw enable || true

echo "Re-login recommended to pick up docker group membership."
