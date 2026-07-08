"""
Tiny demo web app.

It exists to make Kubernetes behavior *visible*:
- Each pod reports its own name (from the downward API) and the app VERSION.
- /healthz is used by the liveness probe.
- /readyz is used by the readiness probe and can be toggled to simulate a
  slow/broken start, so you can demonstrate that traffic only flows to
  Ready pods.
- /crash lets you kill a pod on demand to show self-healing.

No external dependencies beyond Flask so the image stays small and builds fast.
"""
import os
import socket
import signal
import time
from flask import Flask, jsonify, make_response, request

app = Flask(__name__)

# POD_NAME is injected via the downward API in the Deployment manifest.
# Fall back to the OS hostname (which, in k8s, is also the pod name).
POD_NAME = os.environ.get("POD_NAME", socket.gethostname())
NODE_NAME = os.environ.get("NODE_NAME", "unknown-node")
VERSION = os.environ.get("APP_VERSION", "v1")
COLOR = os.environ.get("APP_COLOR", "#1C7293")

# Readiness can be flipped at runtime via /toggle-ready for demo purposes.
_ready = True
_started_at = time.time()


@app.route("/")
def index():
    uptime = int(time.time() - _started_at)
    response = make_response(f"""<!doctype html>
<html><head><meta charset="utf-8"><title>K8s Demo · {VERSION}</title>
<meta http-equiv="refresh" content="1">
<style>
  body {{ font-family: system-ui, sans-serif; background: {COLOR};
         color: #fff; display: flex; align-items: center; justify-content: center;
         height: 100vh; margin: 0; }}
  .card {{ text-align: center; }}
  .v {{ font-size: 4rem; font-weight: 800; letter-spacing: 2px; }}
  .pod {{ font-family: ui-monospace, monospace; opacity: .9; margin-top: .5rem; }}
  .meta {{ opacity: .7; margin-top: 1.5rem; font-size: .9rem; }}
</style></head>
<body><div class="card">
  <div class="v">{VERSION}</div>
  <div class="pod">pod: {POD_NAME}</div>
  <div class="meta">node: {NODE_NAME} &middot; uptime: {uptime}s &middot; auto-refresh 1s</div>
</div></body></html>"""
    )
    response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, max-age=0"
    response.headers["Pragma"] = "no-cache"
    return response


@app.route("/api")
def api():
    response = jsonify(pod=POD_NAME, node=NODE_NAME, version=VERSION,
                       uptime=int(time.time() - _started_at), ready=_ready)
    response.headers["Cache-Control"] = "no-store, no-cache, must-revalidate, max-age=0"
    response.headers["Pragma"] = "no-cache"
    return response


@app.route("/healthz")
def healthz():
    # Liveness: process is alive. Always 200 unless we've been told to crash.
    return ("ok", 200)


@app.route("/readyz")
def readyz():
    # Readiness: should this pod receive traffic right now?
    if _ready:
        return ("ready", 200)
    return ("not ready", 503)


@app.route("/toggle-ready", methods=["POST", "GET"])
def toggle_ready():
    global _ready
    _ready = not _ready
    return jsonify(ready=_ready)


@app.route("/crash", methods=["POST", "GET"])
def crash():
    # Self-healing demo: exit hard so the container dies and k8s restarts it.
    def _die():
        time.sleep(0.3)
        os.kill(os.getpid(), signal.SIGKILL)
    import threading
    threading.Thread(target=_die, daemon=True).start()
    return ("crashing this pod in 0.3s — watch kubectl get pods\n", 200)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
