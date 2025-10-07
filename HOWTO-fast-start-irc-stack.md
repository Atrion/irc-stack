# Fast Start: Deploy Your Free IRC Server (UnrealIRCd + Anope) — Step‑by‑Step

This guide turns the quick-start into a **thorough, copy‑pasteable runbook**.  
It assumes you’ll deploy on a **$0 VM** (Oracle Cloud Always Free *or* Google Cloud e2‑micro), with config stored in **GitHub** and deployed via **Docker Compose** and **GitHub Actions**.

> **Result:** A public IRC server reachable at `irc.example.org:6697` (TLS), with Anope services (NickServ/ChanServ/etc).

---

## 0) Prerequisites

- A **domain** you control (e.g., `example.org`) so you can point `irc.example.org` at your VM.
- A **GitHub** account and a repo containing the provided stack (this project’s ZIP or your fork).
- Ability to create an SSH key and use a terminal (Windows: PowerShell; macOS/Linux: Terminal).

---

## 1) Make / Fork the Repo

1. If you downloaded the ZIP, create a new GitHub repo (e.g., `irc-stack`) and push the contents:
   ```bash
   git init
   git remote add origin git@github.com:atrion/irc-stack.git
   git add .
   git commit -m "Initial IRC stack"
   git branch -M main
   git push -u origin main
   ```

2. If you **forked** instead, just clone your fork locally to edit configs:
   ```bash
   git clone git@github.com:atrion/irc-stack.git
   cd irc-stack
   ```

---

## 2) Create a $0 VM (Choose **one**)

### Option A — Oracle Cloud “Always Free”
1. Create an **Always Free** VM (Ubuntu or Debian recommended; `Ampere A1` is great).
2. Assign a **public IPv4** address (note it).
3. In **Networking (VCN / Security Lists or NSGs)**, open **ingress** TCP on ports:
   - `22` (SSH), `6667` (IRC plaintext — optional), `6697` (IRC TLS — **required**).
4. Ensure your **local firewall**/router does not block outbound SSH.

### Option B — Google Cloud **e2‑micro** (Always Free)
1. Create an **e2‑micro** VM (Ubuntu/Debian) in an eligible free-tier region.
2. Ensure it has an **external IPv4**; reserve it if you want it static.
3. In **VPC Firewall**, allow inbound **TCP 22/6667/6697**.

> Keep the VM’s public IP handy — you’ll need it for SSH and DNS.

---

## 3) Generate an SSH key (if you don’t have one)

On your **local** machine:
```bash
ssh-keygen -t ed25519 -C "irc-stack" -f ~/.ssh/irc_stack_ed25519
# Press Enter for no passphrase (or set one if you prefer)
```

Copy the **public key** (the `*.pub` file) into your VM user’s `~/.ssh/authorized_keys` (cloud consoles often let you paste a key at VM creation). Test:
```bash
ssh -i ~/.ssh/irc_stack_ed25519 <user>@<VM_PUBLIC_IP>
```

---

## 4) Provision the VM (Docker + firewall)

SSH into the VM and run the included provision script (Oracle or GCP — both install Docker & open ports with `ufw`):
```bash
# Upload the script or copy-paste it from the repo
bash scripts/provision_oracle.sh
# or
bash scripts/provision_gcp.sh
```
Then **log out and back in** so your user picks up Docker group membership.

Verify:
```bash
docker --version
docker compose version   # compose plugin
sudo ufw status
```

---

## 5) Point DNS to your VM

At your DNS provider, create an **A record**:
- `irc.example.org` → `<VM_PUBLIC_IP>`

(Optional) Add AAAA for IPv6 if your VM has it.

> DNS changes can take a few minutes to propagate.

---

## 6) Prepare repo config (one‑time edits)

1. Copy environment template and edit:
   ```bash
   cp .env.example .env
   # Open .env and set:
   # IRC_DOMAIN=irc.example.org
   # IRC_NETWORK_NAME=FromGravelHillNet  (or your choice)
   # ADMIN_NAME=Your Name
   # ADMIN_EMAIL=you@example.org
   # TZ=America/Moncton
   # LINK_PASSWORD=change-this-to-a-long-random-string
   ```
2. Open `unrealircd/conf/unrealircd.conf` and:
   - Replace `{IRC_DOMAIN}` with your domain (e.g., `irc.example.org`).
   - Change `cloak-keys` to **three long random** strings.
   - Keep `services.{IRC_DOMAIN}` consistent with your domain.
3. Open `anope/conf/services.conf` and:
   - Ensure `password` matches `LINK_PASSWORD` in `.env`.
   - Change `module { name = "enc_none" }` later to a real encoder for production (e.g., `enc_sha256`).

**Commit & push** your changes:
```bash
git add .env unrealircd/conf/unrealircd.conf anope/conf/services.conf
git commit -m "Configure domain, network, and link password"
git push
```

---

## 7) Obtain TLS certificates

**Option A — Simple HTTP challenge on the VM**
1. SSH to VM and **stop Docker** briefly (to free port 80):
   ```bash
   sudo systemctl stop docker
   ```
2. Run the helper:
   ```bash
   /opt/ircstack/scripts/renew_certs.sh irc.example.org you@example.org
   ```
   This uses `certbot` standalone to fetch and then copies certs into `/opt/ircstack/certs`.

3. Restart Docker:
   ```bash
   sudo systemctl start docker
   ```

**Option B — DNS challenge** (if port 80 is blocked or you prefer)
- Use `acme.sh` or a Certbot DNS plugin for your provider, then place:
  - `/opt/ircstack/certs/fullchain.pem`
  - `/opt/ircstack/certs/privkey.pem`

---

## 8) Choose your deployment flow

### A) **GitHub Actions (recommended)**

1. In your GitHub repo, add **Actions Secrets** (Settings → Secrets and variables → Actions):
   - `SSH_HOST` = your VM public IP or hostname
   - `SSH_USER` = your SSH user (e.g., `ubuntu`, `opc`, or your created user)
   - `SSH_PRIVATE_KEY` = contents of your private key (e.g., `~/.ssh/irc_stack_ed25519`)
   - `SSH_PORT` = `22` (or your custom SSH port)

2. Trigger the workflow:
   - Push to `main` **or**
   - Go to **Actions → Deploy IRC Stack → Run workflow**.

The workflow:
- Rsyncs the repo to `/opt/ircstack` on the VM.
- Runs `docker compose pull && docker compose up -d`.

### B) **Manual (SSH)**
```bash
ssh -i ~/.ssh/irc_stack_ed25519 <user>@<VM_PUBLIC_IP>
sudo mkdir -p /opt/ircstack && sudo chown -R $USER:$USER /opt/ircstack
cd /opt/ircstack
git clone https://github.com/<you>/irc-stack .
cp -n .env.example .env
docker compose pull
docker compose up -d
```

---

## 9) Verify the server

On the VM:
```bash
cd /opt/ircstack
docker compose ps
docker compose logs -f unrealircd
```

From your **local** machine, test TLS:
```bash
openssl s_client -connect irc.example.org:6697 -servername irc.example.org
```
You should see a valid cert and an IRC banner.

---

## 10) Connect and create your first channel

Use a client like **HexChat**, **WeeChat**, **irssi**, or **LimeChat**:

1. Add a network/server: `irc.example.org` port **6697**, **SSL/TLS enabled**.
2. Set your nickname and connect.
3. Register your nick (Anope / NickServ):
   ```
   /msg NickServ REGISTER <password> <email>
   /msg NickServ IDENTIFY <password>
   ```
4. Create and lock a channel:
   ```
   /join #fromgravelhill
   /msg ChanServ REGISTER #fromgravelhill
   /mode #fromgravelhill +ntC   # only ops can set topic; no external msgs; block CTCP
   /topic #fromgravelhill Welcome to FromGravelHill IRC!
   ```

---

## 11) Disable plaintext (recommended)

By default, the compose maps `6667` and `6697`. To **disable plaintext** on the public internet:

1. In `docker-compose.yml`, **remove or comment** the line mapping `6667:6667`.
2. In `unrealircd/conf/unrealircd.conf`, remove or comment the `listen { port 6667; ... }` block.
3. Open firewall to allow **6697** only.
4. Redeploy:
   ```bash
   docker compose up -d
   ```

---

## 12) Secure & harden (must‑do)

- Replace `enc_none` with `enc_sha256` (or better) in Anope.
- Use strong `cloak-keys` (three unique long random strings).
- Rotate `LINK_PASSWORD` and any service/operator passwords.
- Set conservative `maxperip` in `allow {}` and enable flood/throttle protections.
- Consider **fail2ban** / provider‑level rate limits.
- Keep OS & images updated:
  ```bash
  sudo apt-get update && sudo apt-get upgrade -y
  cd /opt/ircstack && docker compose pull && docker compose up -d
  ```

---

## 13) Backups & restore

Create a quick backup (configs + certs + Anope data):
```bash
/opt/ircstack/scripts/backup.sh
# Output: /opt/ircstack-backup-YYYYmmdd-HHMMSS.tgz
```

To restore, untar to `/opt/ircstack` and `docker compose up -d`.

---

## 14) Troubleshooting

- **Ports closed:** Check cloud firewall (OCI Security Lists / GCP VPC Firewall) **and** `ufw`.
- **TLS fails:** Ensure cert files are present and readable at `/opt/ircstack/certs/`.
- **Services not linking:** Make sure Anope `password` equals UnrealIRCd `LINK_PASSWORD`; check container network names.
- **Docker compose missing:** Ensure you installed the Compose **plugin** (`docker compose version`).
- **Logs:**  
  ```bash
  docker compose logs -f unrealircd
  docker compose logs -f anope
  ```

---

## 15) Next steps (optional)

- Create more channels.
- Add a landing web page that explains how to join.
- Explore **Matrix** and bridging if you want a modern client UX alongside IRC.
- Add CI for nightly `docker compose pull` (or use Watchtower) to keep images fresh.

---

### You’re live!
Your community can now connect at:  
**`irc.example.org:6697` (TLS)**

Use NickServ/ChanServ to manage users and channels, and keep an eye on `docs/06-hardening-and-ops.md` for ongoing security.
