# Managing the Server

Common commands:
```bash
docker compose ps
docker compose logs -f unrealircd
docker compose exec unrealircd ircdctl reload   # if available; else restart container
docker compose restart unrealircd
docker compose restart anope
```

Backups:
```bash
/opt/ircstack/scripts/backup.sh
```

Upgrading images:
```bash
docker compose pull
docker compose up -d
```

Where things live:
- UnrealIRCd config: `/opt/ircstack/unrealircd/conf/unrealircd.conf`
- MOTD: `/opt/ircstack/unrealircd/motd/ircd.motd`
- Anope config: `/opt/ircstack/anope/conf/services.conf`
- Certs: `/opt/ircstack/certs/*.pem`
