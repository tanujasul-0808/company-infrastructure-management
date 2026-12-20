# Company Infrastructure Management

## 1. Project Overview

Company Infrastructure Management is a Python Flask-based application deployed on an Ubuntu Linux environment. It demonstrates server administration, automated deployment, reverse proxy configuration, network security and system monitoring.

## 2. Architecture

The application uses the following architecture:

Client → Nginx → Gunicorn → Flask Application

- **Nginx:** Handles incoming HTTP requests on port 80.
- **Gunicorn:** Runs the Flask application on localhost port 8000.
- **Flask:** Provides application routes and health monitoring.
- **Systemd:** Manages the application as a background service.
- **UFW:** Controls incoming and outgoing network traffic.

## 3. Project Structure

- `app/` – Flask application and HTML templates.
- `config/` – Application configuration files.
- `docs/` – Project documentation and screenshots.
- `nginx/` – Nginx reverse proxy configuration.
- `scripts/` – Monitoring scripts.
- `systemd/` – Background service configuration.
- `setup.sh` – Automated Ubuntu setup script.
- `requirements.txt` – Python dependencies.

## 4. Installation and Deployment

1. Install Ubuntu system packages.
2. Create a dedicated service user named `appuser`.
3. Create a Python virtual environment.
4. Install Flask and Gunicorn.
5. Configure the systemd service.
6. Configure Nginx as a reverse proxy.
7. Enable and start the application service.

Run the setup script:

```bash
chmod +x setup.sh
./setup.sh
```

## 5. Security Configuration

- UFW firewall enabled.
- Incoming traffic denied by default.
- SSH (22), HTTP (80) and HTTPS (443) allowed.
- Root SSH login disabled.
- SSH public-key authentication enabled.
- Password authentication disabled.
- Gunicorn listens only on localhost.

## 6. Monitoring

The `scripts/health_check.sh` script monitors:

- Disk usage.
- Memory usage.
- CPU usage.
- Application health.
- Systemd application service.
- Nginx service.

Monitoring results are saved with timestamps in `/var/log/company-app/monitor.log`.

## 7. Testing

Application health:

```bash
curl http://127.0.0.1/health
```

Nginx configuration:

```bash
sudo nginx -t
```

Application service:

```bash
sudo systemctl status company-app
```

Network connectivity:

```bash
ping -c 4 google.com
dig google.com
```

## 8. Troubleshooting

- If the application fails, inspect `journalctl -u company-app`.
- If Nginx fails, run `sudo nginx -t`.
- If the application is unreachable, check ports using `sudo ss -tulpn`.
- If monitoring fails, inspect the monitoring log.

## 9. Conclusion

This project demonstrates Linux server management, application deployment, network security, monitoring automation and Git-based version control. It provides a structured approach to managing a small company's application infrastructure.
Merge conflict demonstration: Version B

