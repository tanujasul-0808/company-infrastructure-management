# Troubleshooting and Recovery

## 1. Application Failure Test

To test application failure, the application service was
deliberately stopped using:

sudo systemctl stop company-app

The following command was used:

curl -i http://127.0.0.1/health

Result: HTTP 502 Bad Gateway.

This happened because Nginx could not communicate with
the stopped Gunicorn backend.

## 2. Recovery Process

The application was restarted using:

sudo systemctl start company-app

The service status was checked using:

sudo systemctl status company-app

The backend was tested using:

curl -i http://127.0.0.1:8000/health

The Nginx endpoint was tested using:

curl -i http://127.0.0.1/health

Result: HTTP 200 OK.

The application returned a healthy JSON response.

## 3. Conclusion

The test demonstrated that Nginx returns a 502 error
when the backend application is unavailable.

After restarting the systemd service, Gunicorn and
Nginx communicated successfully and the application
returned to a healthy state.
