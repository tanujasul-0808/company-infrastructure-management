# System Architecture

## Architecture Diagram

```mermaid
flowchart TD
    A[Client / Browser] --> B[Nginx Reverse Proxy :80]
    B --> C[Gunicorn :8000]
    C --> D[Flask Application]
    D --> E[Health Endpoint /health]
    F[Systemd] --> C
    G[Monitoring Script] --> E
```
## HTTP Request Flow

1. Client sends an HTTP request to the server IP.
2. DNS resolves the domain name into an IP address.
3. The request reaches the server.
4. Nginx receives the request on port 80.
5. Nginx forwards it to Gunicorn on 127.0.0.1:8000.
6. Gunicorn passes it to the Flask application.
7. Flask processes the request and returns a response.
8. Nginx sends the response back to the client.

## Network Layers

- Application Layer: HTTP and DNS.
- Transport Layer: TCP ports 80 and 8000.
- Internet Layer: IP addressing and routing.
- Network Access Layer: Transfers data through the network interface.

## Troubleshooting
Check the service:

```bash
sudo systemctl status company-app
```

### Nginx configuration error

```bash
sudo nginx -t
```

### Check listening ports

```bash
sudo ss -tulpn
```

### Test application health

```bash
curl http://127.0.0.1/health
```

### Application unavailable
```bash
sudo systemctl status company-app
