#!/usr/bin/env bash
# 02-deploy.sh — deploy the stateless app + stateful db, then open access.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Applying manifests"
kubectl apply -f k8s/01-web-deployment.yaml
kubectl apply -f k8s/03-db-statefulset.yaml

echo "==> Waiting for web pods to become Ready"
kubectl rollout status deploy/web --timeout=120s

echo "==> Waiting for db to become Ready"
kubectl rollout status statefulset/db --timeout=120s

echo
echo "==> Current state:"
kubectl get pods -o wide
echo
echo "Open the app in your browser through the apiserver proxy (leave this running):"
echo "    kubectl proxy --port=8001"
echo "    http://localhost:8001/api/v1/namespaces/default/services/web:80/proxy/"
echo "Then refresh the page and watch the pod name switch between Ready pods."
echo
echo "Next: ./scripts/03-selfheal.sh"
