#!/usr/bin/env bash
# 01-build.sh — build the demo image in two versions (v1 teal, v2 green).
#
# With Rancher Desktop's dockerd/Moby engine, images built here are visible to
# the k3s cluster automatically — no registry push needed. (imagePullPolicy is
# IfNotPresent so the cluster uses the local image.)
set -euo pipefail
cd "$(dirname "$0")/../app"

echo "==> Building k8s-demo:v1 (teal)"
docker build -t k8s-demo:v1 .

# v2 is the same code with a different version label + color, to make the
# rollout visually obvious in the browser.
echo "==> Building k8s-demo:v2 (green)"
docker build -t k8s-demo:v2 \
  --label demo=v2 \
  - <<'EOF'
FROM k8s-demo:v1
ENV APP_VERSION=v2 \
    APP_COLOR=#2C5F2D
EOF

echo
echo "==> Images built:"
docker images | grep k8s-demo || true
echo
echo "Next: ./scripts/02-deploy.sh"
