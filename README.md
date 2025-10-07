# IRC Stack — UnrealIRCd + Anope (Services) — Docker, GitHub Actions, Free VM

This repo gives you a **turn‑key IRC server** with **UnrealIRCd** and **Anope services** (NickServ/ChanServ/etc), deployable to a **$0 “always-free” VM** (e.g., Oracle Cloud or Google Cloud e2‑micro).

- **Config in Git** (this repo) ✅
- **Docker Compose** to run UnrealIRCd + Anope ✅
- **TLS (6697)** ready — bring your Let’s Encrypt certs ✅
- **GitHub Actions** for one‑click deploy via SSH ✅
- **Obsidian/GitHub‑friendly docs** ✅

> **Why a VM?** Free app hosts typically **don’t** expose arbitrary TCP ports with a dedicated IPv4. IRC needs **6667/6697**. Free VMs (Oracle “Always Free”, GCP e2‑micro) let you open real TCP ports with a public IP.

---

## Quick Start (10,000‑ft)

1. **Create a $0 VM** (Oracle Always Free *or* GCP e2‑micro). See `docs/01-free-vm-setup.md`.
2. **Open ports** `6697` (TLS) and `6667` in both cloud firewall and on the VM (`ufw`).  
3. **Install Docker** on the VM.  
4. **(Optional) Obtain TLS certs** for your IRC domain (e.g., `irc.example.org`), place them under `certs/` on the server.  
5. **Fork/clone this repo**, push your custom config.
6. **Set GitHub Secrets** and **Deploy** with the included workflow (or run `docker compose up -d` directly on the VM).

- Connect with an IRC client to: `irc.example.org:6697` (TLS).

---

## Repo Layout

```
.
├─ docker-compose.yml
├─ .env.example
├─ certs/                      # place fullchain.pem + privkey.pem here (or use self-signed to test)
├─ unrealircd/
│  ├─ conf/unrealircd.conf     # main server config (edit me)
│  └─ motd/ircd.motd           # server MOTD
├─ anope/
│  ├─ conf/services.conf       # Anope config (edit me)
│  └─ data/.gitkeep
├─ scripts/
│  ├─ provision_oracle.sh      # one-time: prepare Oracle VM
│  ├─ provision_gcp.sh         # one-time: prepare GCP VM
│  ├─ bootstrap_irc.sh         # one-time: create dirs/permissions on the VM, pull up stack
│  ├─ renew_certs.sh           # optional helper for certbot/acme.sh
│  └─ backup.sh                # tar up configs & data
├─ .github/workflows/deploy.yml
└─ docs/
   ├─ 00-overview.md
   ├─ 01-free-vm-setup.md
   ├─ 02-dns-and-tls.md
   ├─ 03-deploy-from-github.md
   ├─ 04-managing-the-server.md
   ├─ 05-clients-and-channels.md
   ├─ 06-hardening-and-ops.md
   ├─ 07-faq.md
   └─ TOPICS-and-CHANNELS.md   # curated pointers for topics we’ve discussed
```

---

## Local run (for testing)

```bash
cp .env.example .env
# (optional) generate self-signed certs just for local testing)
# openssl req -x509 -newkey rsa:2048 -nodes -keyout certs/privkey.pem -out certs/fullchain.pem -days 365 -subj "/CN=localhost"

docker compose pull
docker compose up -d
docker compose logs -f
```

Then point a client at `localhost:6667` (plaintext) or `localhost:6697` (if you created self-signed certs).

---

## License

MIT — see `LICENSE`.
