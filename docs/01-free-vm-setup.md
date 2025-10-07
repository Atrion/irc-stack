# $0 VM Setup (Oracle or GCP)

## Option A: Oracle Cloud “Always Free”
1. Create an **Always Free** VM (Ampere A1 or micro). Choose Ubuntu/Debian.
2. Assign a public IPv4. Note the IP.
3. Open **ingress**: TCP **22**, **6667**, **6697** in OCI **Security Lists** / **Network Security Groups**.
4. SSH in and run `scripts/provision_oracle.sh`.

## Option B: Google Cloud e2‑micro (Always Free)
1. Create an **e2‑micro** in an eligible free region (e.g., `us-west1`). Ubuntu/Debian.
2. Assign and reserve an **Ephemeral/Static** external IPv4.
3. In **VPC firewall**, allow TCP **22/6667/6697**.
4. SSH in and run `scripts/provision_gcp.sh`.

> **Tip:** Re-login after provisioning so your user has Docker group membership.
