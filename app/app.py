from flask import Flask, jsonify, render_template
from datetime import datetime, timezone

app = Flask(__name__)

@app.route("/")
def home():
    return render_template("index.html")

@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "application": "Company Infrastructure Management",
        "timestamp": datetime.now(timezone.utc).isoformat()
    }), 200
@app.route("/ready")
def ready():
    return jsonify({
        "status": "ready",
        "message": "Application is ready to accept requests."
    }), 200

@app.route("/about")
def about():
    return jsonify({
        "application": "Company Infrastructure Management",
        "version": "1.0",
        "description": "A web application deployed using DevOps practices."
    })

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=5000, debug=True)
