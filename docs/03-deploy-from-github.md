# Deploy from GitHub

## One-time
- Fork this repo.
- Add **Secrets** in `Settings → Secrets and variables → Actions`:
  - `SSH_HOST` — VM IP or hostname
  - `SSH_USER` — your SSH user
  - `SSH_PRIVATE_KEY` — contents of your private key (e.g., ed25519)
  - `SSH_PORT` — optional, default 22

## Use the workflow
- Push to `main` or run **Actions → Deploy IRC Stack → Run workflow**.
- The workflow **syncs** this repo to `/opt/ircstack` then runs:
  ```
  docker compose pull
  docker compose up -d
  ```

## Manual fallback
SSH into the VM:
```bash
cd /opt/ircstack
docker compose pull
docker compose up -d
docker compose logs -f
```
