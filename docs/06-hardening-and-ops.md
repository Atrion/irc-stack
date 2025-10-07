# Hardening & Ops Checklist

- Disable plaintext **6667** on the public internet (use **6697 + TLS** only).
- Rotate **LINK_PASSWORD** and service passwords; don’t commit real secrets.
- Set proper **cloak-keys** in `unrealircd.conf`.
- Restrict **maxperip**, enable **flood**/**spam** protections.
- Set channel modes (`+C +M +n +t` etc. to taste).
- Consider fail2ban or network-level rate limits.
- Regularly update Docker images and your VM.
- Keep good backups of `conf/` and `certs/`.
