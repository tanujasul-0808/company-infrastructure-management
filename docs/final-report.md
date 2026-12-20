




# Company Infrastructure Management
## DevOps 1 – Final Project Report

**Student Name:** Tanuja Sul  
**Project:** Company Infrastructure Management  
**Version:** 1.0

---

## 1. Introduction

The Company Infrastructure Management project focuses on deploying, managing, securing and monitoring a web application using DevOps practices.

The project uses Ubuntu Linux as the server environment, Python Flask for the application, Gunicorn as the application server and Nginx as the reverse proxy.

The main objective is to understand how a web application can be deployed in a production-style environment with proper process management, network security, automation and monitoring.

## 2. Project Objectives

The main objectives are:

- Prepare and configure an Ubuntu server environment.
- Create a dedicated system user for application execution.
- Deploy a Flask application using Gunicorn.
- Configure Nginx as a reverse proxy.
- Implement SSH key-based authentication.
- Configure firewall rules to restrict incoming traffic.
- Automate server setup using a Bash script.
- Monitor CPU, memory, disk and application health.
- Use Git and GitHub for version control and collaboration.
- Test application failure and recovery.

## 2.1 Server Preparation

The project was developed and configured in an Ubuntu Linux environment using the terminal. The required tools and packages were installed before deploying the application.

A dedicated system user named `appuser` was created to run the Flask application. This avoids running the application with root privileges and provides better security.

The application files were placed in `/opt/company-infrastructure-management`. Appropriate ownership and directory permissions were configured so that the application could run under the dedicated service account.

A Python virtual environment was created to isolate the application's dependencies from the system Python installation. Flask and Gunicorn were installed using the project's requirements file.

The application configuration was stored separately from the source code in an environment file. This allowed Gunicorn settings to be managed without hard-coding them into the application.


## 3. System Architecture

The project follows a three-layer application architectures.


### Architecture Diagram

```text
             Client / Web Browser
                      |
                      | HTTP Request (Port 80)
                      |
                   NGINX
                Reverse Proxy
                      |
                      | HTTP (127.0.0.1:8000)
                      |
                  GUNICORN
               Application Server
                 (2 Workers)
                      |
                      |
                 FLASK APP

                      |
             Application Endpoints
              /     /       \
           Home   Health    About
```
### Deployment Process

The Flask application runs through Gunicorn, which acts as the production application server. Gunicorn is configured with two worker processes and listens only on the local address `127.0.0.1:8000`.

Systemd manages the application as a background service. It automatically restarts the application if the process stops unexpectedly.

Nginx acts as a reverse proxy and accepts incoming HTTP requests on port 80. It forwards these requests to Gunicorn and returns the application response to the client.
## 4. Networking and Security


### 4.1 HTTP Request Flow

When a user accesses the application, the request follows this path:

1. The browser sends an HTTP request to the server.
2. Nginx receives the request on port 80.
3. Nginx forwards the request to Gunicorn on 127.0.0.1:8000.
4. Gunicorn passes the request to the Flask application.
5. Flask processes the request and returns a response.
6. Nginx sends the response back to the browser.

### 4.2 Network Layers

The application uses different networking layers:

- Application Layer: HTTP and DNS.
- Transport Layer: TCP.
- Network Layer: IP addressing and routing.
- Data Link Layer: Communication over the local network interface.

DNS was tested using `dig google.com`, and external connectivity was tested using `ping`.

### 4.3 Firewall Configuration

UFW (Uncomplicated Firewall) was configured to control incoming network traffic.

The firewall allows:

| Port | Service | Purpose |
|---|---|---|
| 22 | SSH | Remote administration |
| 80 | HTTP | Web application |
| 443 | HTTPS | Secure web traffic |

Incoming traffic is denied by default, while outgoing traffic is allowed.

### 4.4 SSH Security

SSH key-based authentication was configured.

The following security settings were verified:

- Public key authentication enabled.
- Password authentication disabled.
- Root login disabled.

These settings improve server security by restricting unauthorized login attempts.

### 4.5 Network Verification

The following commands were used:

```bash
sudo ufw status
sudo ss -tulpn
dig google.com
ping -c 4 google.com
curl -I http://127.0.0.1
```

## 5. Monitoring and Automation

A Bash monitoring script was developed to monitor the health and performance of the application and server.

The script is located at:

`scripts/health_check.sh`

### 5.1 Monitoring Features

The script checks:

- Disk usage.
- Memory usage.
- CPU usage.
- Application health through the `/health` endpoint.
- Company application service status.
- Nginx service status.

A warning is generated when CPU, memory or disk usage exceeds 80%.

### 5.2 Monitoring Logs

Monitoring results are stored in:

`/var/log/company-app/monitor.log`

Each log entry contains a timestamp and the result of the check.

### 5.3 Automation Script

The project includes a `setup.sh` script that automates server preparation and deployment.

It performs the following tasks:

1. Installs required packages.
2. Creates the application service user.
3. Creates the application directory and Python virtual environment.
4. Installs application dependencies.
5. Copies the environment configuration.
6. Configures systemd and Nginx.
7. Enables and starts the application and Nginx services.

The script is designed to simplify deployment on a fresh Ubuntu server.

## 6. Testing and Verification

The application was tested using automated unit tests and manual deployment checks.

Four automated tests were executed:

| Test | Result |
|---|---|
| Homepage endpoint | Passed |
| Health endpoint | Passed |
| About endpoint | Passed |
| Readiness endpoint | Passed |

All four tests completed successfully.

The application was also tested through Nginx and returned HTTP 200 OK.

### 6.1 Manual Testing Results

In addition to automated unit testing, the application was verified using Linux networking and service management commands.

The following observations were recorded:

| Verification | Observed Result |
|---|---|
| Application health check | Healthy |
| HTTP request through Nginx | HTTP 200 OK |
| Gunicorn service | Running |
| Nginx service | Running |
| DNS lookup using dig | Successful |
| Network connectivity using ping | 0% packet loss |
| Firewall configuration | Active |

The `curl` command was used to verify HTTP responses, while `systemctl` was used to check the status of background services.

The `ss` command helped verify that Gunicorn was listening only on the local interface and Nginx was accepting HTTP connections.

All the major deployment and connectivity checks were successful.


## 7. Git and Version Control

Git and GitHub were used to manage the project source code and maintain its development history.

The project repository contains multiple meaningful commits documenting the development process.

### 7.1 Branching and Pull Requests

Two separate feature branches were created:

- `feature/application-info`
- `feature/application-tests`

Both branches were merged into the main branch through GitHub Pull Requests.

### 7.2 Merge Conflict Demonstration

A merge conflict was deliberately created by modifying the README file independently in two branches.

The conflict was resolved manually by retaining both changes.

The resolution was committed and pushed to GitHub.

### 7.3 Version Tagging

The final project version was tagged as `v1.0`.

## 8. Failure Testing and Troubleshooting

A failure and recovery test was performed to verify application reliability.

### Failure Scenario

The application service was deliberately stopped using:

```bash
sudo systemctl stop company-app

```

When the health endpoint was accessed, Nginx returned HTTP 502 Bad Gateway because the backend application was stopped.

### Recovery

The application was restarted using:

```bash
sudo systemctl start company-app
```

After restarting, both the direct application health check and the Nginx health check returned healthy responses.

This test demonstrated the importance of service monitoring and recovery procedures.

## 8.1 Challenges Faced and Solutions

During the project implementation, some configuration and deployment issues were encountered.

**1. Application service management**

The application was configured to run as a background service using systemd. The service configuration was checked and corrected to ensure that Gunicorn started with the required environment settings.

**2. Nginx reverse proxy configuration**

The Nginx configuration was tested using `nginx -t` before restarting the service. This helped verify the configuration and avoid deployment errors.

**3. Application failure**

During failure testing, stopping the application service caused Nginx to return a 502 Bad Gateway response. The issue was resolved by restarting the application service and verifying the health endpoint.

**4. Git merge conflict**

Two branches independently modified the README file. The conflict was resolved manually by retaining both changes and committing the final version.

These challenges provided practical experience in troubleshooting Linux services, configuring web servers and managing source code using Git.



## 9. Conclusion

The Company Infrastructure Management project successfully demonstrates the implementation of DevOps practices for deploying and managing a web application.

The project includes server preparation, application deployment, reverse proxy configuration, network security, monitoring, automation and version control.

Flask and Gunicorn were used to run the application, while Nginx handled incoming HTTP requests. Systemd ensured reliable application process management.

The monitoring script helped track system resources and application health. The setup script simplified the deployment process.

Git and GitHub were used to maintain the project history, demonstrate branching, resolve merge conflicts and manage the final version.

The failure and recovery test demonstrated how application availability can be restored after a service interruption.

Overall, this project provided practical experience in Linux administration, networking, application deployment, automation, security and DevOps workflows.

---

**Project Version:** 1.0  
**Repository:** https://github.com/tanujasul-0808/company-infrastructure-management
