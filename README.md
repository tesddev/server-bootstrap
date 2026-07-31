# Server Bootstrap

An idempotent Bash script that provisions a production-ready Ubuntu 22.04 server with SSH hardening, UFW firewall, Nginx web server, and free Let's Encrypt SSL certificate in a single run.

🚀 **Live demo:** [https://tes-devops.duckdns.org](https://tes-devops.duckdns.org)  
📖 **Read the article:** [Medium](https://medium.com/@tesleem.amuda/how-i-automated-ubuntu-server-hardening-with-one-script-21766c2e6842?sharedUserId=tesleem.amuda) • [Dev.to](https://dev.to/tesddev/how-i-automated-ubuntu-server-hardening-with-one-script-209a) • [Hashnode](https://tesddev.hashnode.dev/how-i-automated-ubuntu-server-hardening-with-one-script)

---

## ✨ Features

- **User Management**: Non-root `deploy` user creation with SSH key authentication and sudo access.
- **SSH Hardening**: Custom SSH port (`2247`), root login disabled, password authentication disabled, and user restriction (`AllowUsers`).
- **UFW Firewall**: Configures firewall rules allowing only essential ports (`2247/tcp`, `80/tcp`, `443/tcp`).
- **Nginx Web Server**: Installs Nginx and serves a custom landing page.
- **Let's Encrypt SSL**: Automatic SSL issuance via Certbot with auto-renewal enabled.
- **Idempotent Execution**: Designed to be safely re-run multiple times without duplicate configurations or errors.

---

## ⚡ Quick Start

```bash
# 1. Copy setup.sh to your fresh Ubuntu 22.04 server
scp -i ~/.ssh/your-key setup.sh ubuntu@YOUR_SERVER_IP:~/

# 2. Connect via SSH and execute setup.sh
ssh -i ~/.ssh/your-key ubuntu@YOUR_SERVER_IP
sudo bash setup.sh
```

After the script finishes successfully, connect via the newly hardened SSH setup:

```bash
ssh -i ~/.ssh/your-key -p 2247 deploy@YOUR_SERVER_IP
```

---

## 🛠️ What the Script Does

| Step | Action | Description |
|:---:|:---|:---|
| **1** | **System Updates** | Updates system package indexes and installs essential dependencies. |
| **2** | **Deploy User Setup** | Creates the `deploy` user, configures sudo privileges, and copies SSH keys. |
| **3** | **SSH Hardening** | Updates SSH configuration to port `2247`, disables password and root auth. |
| **4** | **Firewall Configuration** | Configures UFW to open ports `2247`, `80`, and `443`, then enables firewall. |
| **5** | **Nginx & Landing Page** | Installs Nginx and deploys a clean landing page displaying server info. |
| **6** | **SSL Certificate** | Requests Let's Encrypt SSL via Certbot for HTTPS termination. |

---

## 🔄 Idempotency

The script is carefully crafted to be **idempotent**, ensuring running it repeatedly produces consistent results without breaking existing services.

- Verifies user existence before `useradd` calls.
- Uses strict `sed` replacements that target exact lines safely.
- Checks Certbot certificate status before requesting new SSL certs.
- Idempotently manages firewall rules using UFW status checks.

---

## ⚙️ Configuration Options

Modify configuration variables near the top of [setup.sh](file:///Users/gigl-mac/Desktop/Projects/Devops/Internship/stage1/server-bootstrap/setup.sh) before running:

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

## 📋 Prerequisites

- Fresh **Ubuntu 22.04 LTS** server instance.
- Domain name pointed to the server's public IP address.
- Cloud Security Group/Firewall allowing inbound ports:
  - `22` (temporary, during initial setup)
  - `2247` (custom SSH port)
  - `80` (HTTP)
  - `443` (HTTPS)
- SSH key pre-configured on default `ubuntu` user.

---

## 👤 Author

**Tesleem Amuda**  
[![GitHub](https://img.shields.io/badge/GitHub-tesddev-181717?style=flat&logo=github)](https://github.com/tesddev) · [![Medium](https://img.shields.io/badge/Medium-Article-12100E?style=flat&logo=medium)](https://medium.com/@tesleem.amuda/how-i-automated-ubuntu-server-hardening-with-one-script-21766c2e6842?sharedUserId=tesleem.amuda) · [![Dev.to](https://img.shields.io/badge/Dev.to-Article-0A0A0A?style=flat&logo=dev.to)](https://dev.to/tesddev/how-i-automated-ubuntu-server-hardening-with-one-script-209a) • [![Hashnode](https://img.shields.io/badge/Hashnode-Article-2962FF?style=flat&logo=hashnode)](https://tesddev.hashnode.dev/how-i-automated-ubuntu-server-hardening-with-one-script) · [![Email](https://img.shields.io/badge/Email-tesleem.amuda%40gmail.com-D14836?style=flat&logo=gmail)](mailto:tesleem.amuda@gmail.com)

---

## 📜 License

[MIT](LICENSE)
