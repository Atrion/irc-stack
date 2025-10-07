# DNS & TLS

1. In your DNS provider, create an **A record** for your IRC domain:
   - `irc.example.org` → your VM’s public IP
2. Obtain TLS certs:
   - Quickest: `scripts/renew_certs.sh irc.example.org admin@example.org`
   - Or use **acme.sh**/Cloud DNS plugins if port 80 is busy.
3. Place `fullchain.pem` and `privkey.pem` in `/opt/ircstack/certs` on the server.
4. `docker compose restart unrealircd` to pick them up.

> For local testing, you can use self-signed certs with OpenSSL; clients will warn until you add trust.
