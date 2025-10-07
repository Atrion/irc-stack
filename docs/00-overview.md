# Overview

This stack runs **UnrealIRCd** + **Anope** services via **Docker Compose**.
- Public TLS port: **6697**
- Optional plaintext: **6667** (discouraged on the public internet)
- All configuration lives in this repo so you can version control changes.

**You need a VM host with a public IP** to expose raw TCP ports (6697/6667). Free options exist (Oracle “Always Free”, Google Cloud e2‑micro). See `01-free-vm-setup.md`.
