
#!/bin/bash

APP_URL="http://127.0.0.1:8000/health"

echo "=================================="
echo "Company Infrastructure Health Check"
echo "=================================="

if curl -fsS "$APP_URL" > /dev/null; then
    echo "Application Status: HEALTHY"
    echo "Health endpoint is responding."
else
    echo "Application Status: UNHEALTHY"
    echo "Health endpoint is not responding."
    exit 1
fi

if systemctl is-active --quiet company-app; then
    echo "Systemd Service: RUNNING"
else
    echo "Systemd Service: STOPPED"
    exit 1
fi

if systemctl is-active --quiet nginx; then
    echo "Nginx Status: RUNNING"
else
    echo "Nginx Status: STOPPED"
    exit 1
fi

echo "=================================="
echo "Health Check Completed"
