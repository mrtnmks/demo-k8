#!/usr/bin/env bash
# 04-rollout.sh — zero-downtime rolling update v1 -> v2, then instant rollback.
set -euo pipefail

echo "############################################################"
echo "# ZERO-DOWNTIME ROLLOUT DEMO"
echo "# Have the service-proxy URL open and a"
echo "# second terminal running:  kubectl get pods -w"
echo "############################################################"
echo

echo "==> Rolling update to v2 (the page turns from teal v1 to green v2)."
echo "    maxUnavailable=0 means no request is ever dropped."
kubectl set image deploy/web web=k8s-demo:v2
kubectl rollout status deploy/web --timeout=120s

echo
echo "==> Rollout history:"
kubectl rollout history deploy/web

echo
read -rp "Press Enter to ROLL BACK to v1 (instant) ..."
kubectl rollout undo deploy/web
kubectl rollout status deploy/web --timeout=120s
echo "    Back to teal v1. Compare to a VM deploy window + manual rollback."
echo
echo "Next: ./scripts/05-autoscale.sh"
