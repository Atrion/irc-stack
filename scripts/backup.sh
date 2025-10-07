#!/usr/bin/env bash
set -euo pipefail
NOW=$(date +"%Y%m%d-%H%M%S")
tar czf "/opt/ircstack-backup-${NOW}.tgz"   -C /opt/ircstack unrealircd/conf unrealircd/motd anope/conf anope/data certs .env
echo "Backup: /opt/ircstack-backup-${NOW}.tgz"
