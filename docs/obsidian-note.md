---
title: "Run Your Own IRC (UnrealIRCd + Anope)"
tags: [irc, sysadmin, self-hosting, docker, unrealircd, anope, oracle, gcp]
---

## Why this?
- Keep **control** of your chat.
- Low resource usage.
- Works great on free‑tier VMs.

## Steps
1. Pick **Oracle Always Free** or **GCP e2‑micro**.
2. Provision VM → open 22/6667/6697 → install Docker (`scripts/provision_*.sh`).
3. Point `irc.example.org` DNS to your VM IP.
4. Get certs → `scripts/renew_certs.sh irc.example.org you@example.org`.
5. Deploy from GitHub (add SSH secrets; run the workflow).
6. Connect via `irc.example.org:6697`, register nick, create channels.

## Oper Tips
- Keep `LINK_PASSWORD` secret.
- Review `docs/06-hardening-and-ops.md` regularly.
- Back up with `scripts/backup.sh`.

## Notes
- If you prefer Matrix, you can run **synapse** and bridge to Libera/your IRC.
