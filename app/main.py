from flask import Flask, jsonify

from app.config import build_app_info

app = Flask(__name__)


@app.route("/", methods=["GET"])
def home():
    app_info = build_app_info(
        app_name="devops-deployment-platform",
        environment="development"
    )

    return jsonify({
    "message": "Application is running",
    "release": "2.0.0",
    **app_info
    })


@app.route("/health", methods=["GET"])
def health():
    return jsonify({
        "status": "healthy"
    }), 200


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
