
#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="/opt/company-infrastructure-management"
APP_USER="appuser"

echo "Starting company infrastructure setup..."

sudo apt update
sudo apt install -y python3-venv nginx curl git ufw

if ! id "$APP_USER" >/dev/null 2>&1; then
    sudo useradd --system --no-create-home --shell /usr/sbin/nologin "$APP_USER"
fi

sudo mkdir -p "$PROJECT_DIR"
sudo cp -r "$SCRIPT_DIR/app" "$PROJECT_DIR/"
sudo python3 -m venv "$PROJECT_DIR/venv"

sudo "$PROJECT_DIR/venv/bin/pip" install -r "$PROJECT_DIR/app/requirements.txt"

sudo chown -R "$APP_USER:$APP_USER" "$PROJECT_DIR"
sudo chmod -R 750 "$PROJECT_DIR"

sudo mkdir -p /etc/company-app
sudo cp "$SCRIPT_DIR/config/company-app.env" /etc/company-app/company-app.env
sudo chmod 640 /etc/company-app/company-app.env

sudo cp "$SCRIPT_DIR/systemd/company-app.service" /etc/systemd/system/company-app.service

sudo cp "$SCRIPT_DIR/nginx/company-app" /etc/nginx/sites-available/company-app
sudo ln -sf /etc/nginx/sites-available/company-app /etc/nginx/sites-enabled/company-app
sudo rm -f /etc/nginx/sites-enabled/default

sudo mkdir -p /var/lib/company-app
sudo chown "$APP_USER:$APP_USER" /var/lib/company-app

sudo mkdir -p /var/log/company-app
sudo touch /var/log/company-app/monitor.log
sudo chmod 755 "$SCRIPT_DIR/scripts/health_check.sh"
sudo cp "$SCRIPT_DIR/scripts/health_check.sh" /usr/local/bin/company-health-check
sudo chmod 755 /usr/local/bin/company-health-check

sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable

sudo systemctl daemon-reload
sudo systemctl enable --now company-app

sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

echo "Setup completed successfully!"
echo "Test: curl http://127.0.0.1/health"
echo "Monitoring: sudo company-health-check"



if [ -s "$HOME/.ssh/authorized_keys" ]; then
    sudo apt install -y openssh-server
    printf 'PubkeyAuthentication yes\nPasswordAuthentication no\nKbdInteractiveAuthentication no\nPermitRootLogin no\n' | sudo tee /etc/ssh/sshd_config.d/00-hardening.conf
    sudo sshd -t
    sudo systemctl restart ssh
else
    echo "SSH hardening skipped: add a public key to ~/.ssh/authorized_keys and rerun"
fi
