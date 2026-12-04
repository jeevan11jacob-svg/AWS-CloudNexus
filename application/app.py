
from flask import Flask, jsonify, render_template

app = Flask(__name__)


@app.route("/")
def home():
    return render_template("index.html")


@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "application": "AWS CloudNexus"
    })


@app.route("/api/info")
def info():
    return jsonify({
        "project": "AWS CloudNexus",
        "version": "1.0",
        "technology": "Python Flask"
    })


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
