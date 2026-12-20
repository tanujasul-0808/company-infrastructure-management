#!/bin/bash
set -e

PROJECT_DIR="/opt/company-infrastructure-management"
APP_USER="appuser"

echo "Starting company infrastructure setup..."

sudo apt update
sudo apt install -y python3-venv nginx curl git ufw

if ! id "$APP_USER" >/dev/null 2>&1; then
    sudo useradd --system --no-create-home --shell /usr/sbin/nologin "$APP_USER"
fi

sudo mkdir -p "$PROJECT_DIR"
sudo cp -r app "$PROJECT_DIR/"

sudo python3 -m venv "$PROJECT_DIR/venv"
sudo "$PROJECT_DIR/venv/bin/pip" install -r "$PROJECT_DIR/app/requirements.txt"

sudo chown -R "$APP_USER:$APP_USER" "$PROJECT_DIR"
sudo chmod -R 750 "$PROJECT_DIR"

sudo cp systemd/company-app.service /etc/systemd/system/
sudo cp nginx/company-app /etc/nginx/sites-available/

sudo ln -sf /etc/nginx/sites-available/company-app /etc/nginx/sites-enabled/company-app
sudo rm -f /etc/nginx/sites-enabled/default

sudo mkdir -p /var/lib/company-app
sudo chown "$APP_USER:$APP_USER" /var/lib/company-app

sudo systemctl daemon-reload
sudo systemctl enable --now company-app
sudo nginx -t
sudo systemctl reload nginx

echo "Setup completed successfully!"
echo "Test: curl http://127.0.0.1/health"
