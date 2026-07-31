#!/usr/bin/env bash
# setup.sh — Stage 0 Idempotent Bootstrap (robust version)
# Domain: tes-devops.duckdns.org | SSH Port: 2247 | User: deploy

set -euo pipefail

# ── FIXED CONFIG ──────────────────────────────────────────────────────
DOMAIN="tes-devops.duckdns.org"
SSH_PORT=2247
DEPLOY_USER="deploy"
YOUR_NAME="Tesleem Amuda"
YOUR_EMAIL="tesleem.amuda@gmail.com"
YOUR_GITHUB="https://github.com/tesddev"
CERTBOT_EMAIL="tesleem.amuda@gmail.com"
SERVER_IP="3.254.71.68"
LOG_FILE="/var/log/setup.log"
# ─────────────────────────────────────────────────────────────────────

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log "========== Stage 0 setup starting =========="
log "Domain: $DOMAIN | SSH Port: $SSH_PORT | Deploy User: $DEPLOY_USER | IP: $SERVER_IP"

# ── 01 System update ─────────────────────────────────────────────────
log "01 — System update & essential packages"
export DEBIAN_FRONTEND=noninteractive
apt-get update -y
apt-get upgrade -y
apt-get install -y curl wget git vim htop ufw net-tools software-properties-common

# ── 02 Deploy user ───────────────────────────────────────────────────
log "02 — Create deploy user (idempotent)"
if id "$DEPLOY_USER" &>/dev/null; then
  log "User $DEPLOY_USER already exists"
else
  adduser --disabled-password --gecos "" "$DEPLOY_USER"
  usermod -aG sudo "$DEPLOY_USER"
  log "Created user $DEPLOY_USER and added to sudo"
fi

# Install clean SSH key (remove AWS forced-command restriction)
mkdir -p /home/"$DEPLOY_USER"/.ssh
if [[ -f /home/ubuntu/.ssh/authorized_keys ]]; then
  # Extract only the pure public key (ssh-ed25519 or ssh-rsa)
  grep -oE 'ssh-(ed25519|rsa) [^ ]+' /home/ubuntu/.ssh/authorized_keys > /home/"$DEPLOY_USER"/.ssh/authorized_keys || true
elif [[ -f /root/.ssh/authorized_keys ]]; then
  grep -oE 'ssh-(ed25519|rsa) [^ ]+' /root/.ssh/authorized_keys > /home/"$DEPLOY_USER"/.ssh/authorized_keys || true
fi
chown -R "$DEPLOY_USER":"$DEPLOY_USER" /home/"$DEPLOY_USER"/.ssh
chmod 700 /home/"$DEPLOY_USER"/.ssh
chmod 600 /home/"$DEPLOY_USER"/.ssh/authorized_keys 2>/dev/null || true
log "Clean SSH key installed for $DEPLOY_USER"

# Passwordless sudo
echo "$DEPLOY_USER ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/"$DEPLOY_USER"
chmod 440 /etc/sudoers.d/"$DEPLOY_USER"

# ── 03 SSH hardening ─────────────────────────────────────────────────
log "03 — SSH hardening"
SSHD_CFG="/etc/ssh/sshd_config"
cp -n "$SSHD_CFG" "${SSHD_CFG}.bak" 2>/dev/null || true

sed -i -E 's/^#?PermitRootLogin.*/PermitRootLogin no/' "$SSHD_CFG"
sed -i -E 's/^#?PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD_CFG"
sed -i -E 's/^#?ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' "$SSHD_CFG"
sed -i -E "s/^#?Port .*/Port $SSH_PORT/" "$SSHD_CFG"
grep -q "^Port " "$SSHD_CFG" || echo "Port $SSH_PORT" >> "$SSHD_CFG"

if grep -q "^AllowUsers" "$SSHD_CFG"; then
  sed -i -E "s/^AllowUsers.*/AllowUsers $DEPLOY_USER/" "$SSHD_CFG"
else
  echo "AllowUsers $DEPLOY_USER" >> "$SSHD_CFG"
fi

sed -i -E 's/^#?ClientAliveInterval.*/ClientAliveInterval 300/' "$SSHD_CFG"
sed -i -E 's/^#?ClientAliveCountMax.*/ClientAliveCountMax 2/' "$SSHD_CFG"
grep -q "^ClientAliveInterval" "$SSHD_CFG" || echo "ClientAliveInterval 300" >> "$SSHD_CFG"
grep -q "^ClientAliveCountMax" "$SSHD_CFG" || echo "ClientAliveCountMax 2" >> "$SSHD_CFG"

# Critical fix for Ubuntu 22.04/24.04
mkdir -p /run/sshd
chmod 755 /run/sshd

sshd -t
systemctl restart ssh || systemctl restart sshd
log "sshd restarted on port $SSH_PORT"

# ── 04 UFW ───────────────────────────────────────────────────────────
log "04 — UFW firewall"
ufw --force reset
ufw default deny incoming
ufw default allow outgoing
ufw allow "$SSH_PORT"/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable
log "UFW enabled"
ufw status verbose | tee -a "$LOG_FILE"

# ── 05 Nginx + custom page ───────────────────────────────────────────
log "05 — Nginx + custom stage0 site"
apt-get install -y nginx

mkdir -p /var/www/stage0
cat > /var/www/stage0/index.html <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Secure Ubuntu Server Bootstrap</title>
  <style>
    body { font-family: monospace; background: #0d1117; color: #c9d1d9; padding: 2rem; }
    a { color: #58a6ff; }
  </style>
</head>
<body>
  <h1>Secure Ubuntu Server Bootstrap</h1>
  <p><strong>Name:</strong> Tesleem Amuda</p>
  <p><strong>Email:</strong> tesleem.amuda@gmail.com</p>
  <p><strong>GitHub:</strong> <a href="https://github.com/tesddev">https://github.com/tesddev</a></p>
  <p>SSH hardened · UFW firewall · Nginx · Let's Encrypt SSL</p>
  <p>Public IP: 3.254.71.68</p>
</body>
</html>
EOF

cat > /etc/nginx/sites-available/stage0 <<EOF
server {
    listen 80;
    server_name $DOMAIN;
    root /var/www/stage0;
    index index.html;

    location / {
        try_files \$uri \$uri/ =404;
    }
}
EOF

ln -sf /etc/nginx/sites-available/stage0 /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl enable nginx
systemctl reload nginx
log "Nginx configured for $DOMAIN"

# ── 06 SSL with Certbot ──────────────────────────────────────────────
log "06 — Let's Encrypt certificate"
apt-get install -y certbot python3-certbot-nginx

if [[ ! -d "/etc/letsencrypt/live/$DOMAIN" ]]; then
  certbot --nginx -d "$DOMAIN" \
    --non-interactive \
    --agree-tos \
    -m "$CERTBOT_EMAIL" \
    --redirect
  log "Certificate obtained for $DOMAIN"
else
  log "Certificate already exists for $DOMAIN — skipping request"
fi

certbot renew --dry-run
log "Certbot renewal dry-run successful"

log "========== Stage 0 setup COMPLETE =========="
log "Live URL : https://$DOMAIN"
log "SSH cmd  : ssh -i ~/.ssh/devops-stage0 -p $SSH_PORT $DEPLOY_USER@$SERVER_IP"
log "Log file : $LOG_FILE"