#!/usr/bin/env bash
# 03-selfheal.sh — demonstrate self-healing two ways.
set -euo pipefail

echo "############################################################"
echo "# SELF-HEALING DEMO"
echo "# Keep a second terminal open running:"
echo "#     kubectl get pods -w"
echo "############################################################"
echo

echo "==> Way 1: delete a pod. The Deployment immediately recreates it."
POD=$(kubectl get pods -l app=web -o jsonpath='{.items[0].metadata.name}')
echo "    Deleting $POD ..."
kubectl delete pod "$POD"
echo "    Watch the -w terminal: a replacement pod appears within seconds."
echo

sleep 3
echo "==> Way 2: crash the process inside a pod (SIGKILL via /crash)."
echo "    The liveness probe + restartPolicy restart the container in place."
echo "    (run this while kubectl proxy is active)"
echo "    Example:"
echo "        kubectl proxy --port=8001 &"
echo "        curl -s http://localhost:8001/api/v1/namespaces/default/services/web:80/proxy/crash"
echo
echo "==> Desired vs actual is always reconciled. Compare to a dead VM that"
echo "    needs a human + a runbook."
echo
echo "Next: ./scripts/04-rollout.sh"
