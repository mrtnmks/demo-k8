#!/usr/bin/env bash
# 00-setup.sh — verify Rancher Desktop is ready before the demo.
set -euo pipefail

echo "==> Checking prerequisites (Rancher Desktop, dockerd/Moby runtime)"

command -v docker  >/dev/null || { echo "ERROR: docker CLI not found. In Rancher Desktop, set Preferences > Container Engine to dockerd (Moby)."; exit 1; }
command -v kubectl >/dev/null || { echo "ERROR: kubectl not found. Rancher Desktop bundles it — is the app running?"; exit 1; }

echo "==> docker:"
docker version --format '    client {{.Client.Version}} / server {{.Server.Version}}' 2>/dev/null \
  || { echo "ERROR: docker daemon not reachable. Is Rancher Desktop running with the dockerd engine?"; exit 1; }

echo "==> Kubernetes cluster:"
kubectl cluster-info | head -n1
kubectl config current-context

echo "==> Nodes:"
kubectl get nodes -o wide

echo "==> Default StorageClass (needed for the stateful demo):"
kubectl get storageclass

echo "==> metrics-server (needed for HPA):"
kubectl get deploy metrics-server -n kube-system >/dev/null 2>&1 \
  && echo "    metrics-server present ✓" \
  || echo "    WARNING: metrics-server not found; HPA step (05) may not scale."

echo
echo "All set. Next: ./scripts/01-build.sh"
