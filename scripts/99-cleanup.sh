#!/usr/bin/env bash
# 99-cleanup.sh — remove everything the demo created.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Deleting workloads"
kubectl delete -f k8s/02-web-hpa.yaml --ignore-not-found
kubectl delete -f k8s/01-web-deployment.yaml --ignore-not-found
kubectl delete -f k8s/03-db-statefulset.yaml --ignore-not-found

echo "==> Deleting the db PersistentVolumeClaim (this destroys the data)"
kubectl delete pvc -l app=db --ignore-not-found

echo "==> Remaining demo resources (should be empty):"
kubectl get pods,svc,hpa,pvc -l 'app in (web,db)' 2>/dev/null || true

echo
echo "Local images k8s-demo:v1 / :v2 are left in place. Remove with:"
echo "    docker rmi k8s-demo:v1 k8s-demo:v2"
