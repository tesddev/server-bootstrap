```markdown
# Server Bootstrap

Idempotent Bash script that provisions a production-ready Ubuntu 22.04 server with SSH hardening, firewall, Nginx, and free SSL in a single run.

**Live demo:** [https://tes-devops.duckdns.org](https://tes-devops.duckdns.org)

---

## Features

- Non-root `deploy` user with SSH key authentication
- SSH hardened (custom port, root login disabled, password auth disabled)
- UFW firewall (only required ports open)
- Nginx serving a custom landing page
- Let's Encrypt SSL with automatic renewal
- Fully idempotent — safe to run multiple times

---

## Quick Start

```bash
# 1. Copy the script to a fresh Ubuntu 22.04 server
scp -i ~/.ssh/your-key setup.sh ubuntu@YOUR_SERVER_IP:~/

# 2. SSH in and run
ssh -i ~/.ssh/your-key ubuntu@YOUR_SERVER_IP
sudo bash setup.sh
```

After the script finishes:

```bash
ssh -i ~/.ssh/your-key -p 2247 deploy@YOUR_SERVER_IP
```

---

## What the Script Does

| Step | Action | Purpose |
|------|--------|---------|
| 1 | System update + essential packages | Ensures the base system is current |
| 2 | Create `deploy` user | Avoids working as root |
| 3 | SSH hardening | Changes port, disables root & password auth, restricts users |
| 4 | UFW configuration | Allows only SSH, HTTP, and HTTPS |
| 5 | Nginx + custom page | Serves a simple landing page |
| 6 | Let's Encrypt | Issues and auto-renews a free SSL certificate |

---

## Idempotency

The script is designed to be **idempotent** — running it multiple times produces the same result without errors or duplicate resources.

This is achieved by:
- Checking if the `deploy` user already exists before creating it
- Using `sed` patterns that are safe to re-apply
- Skipping certificate issuance if a valid cert already exists
- Using `--force` flags only where necessary and non-destructive

---

## Configuration

Edit the variables at the top of `setup.sh` before running:

```bash
DOMAIN="tes-devops.duckdns.org"
SSH_PORT=2247
DEPLOY_USER="deploy"
YOUR_NAME="Tesleem Amuda"
YOUR_EMAIL="tesleem.amuda@gmail.com"
YOUR_GITHUB="https://github.com/tesddev"
SERVER_IP="3.254.71.68"
```

---

## Requirements

- Fresh Ubuntu 22.04 LTS server
- Domain pointing to the server’s public IP (DuckDNS or any DNS provider)
- Security Group / firewall allowing ports `22` (temporary), `2247`, `80`, and `443`
- SSH key already added to the default `ubuntu` user

---

## Author

**Tesleem Amuda**  
[GitHub](https://github.com/tesddev) · [Email](mailto:tesleem.amuda@gmail.com)

---

## License

MIT
```
