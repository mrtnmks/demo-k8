#!/usr/bin/env bash
# 05-autoscale.sh — apply the HPA, generate CPU load, watch pods scale out/in.
set -euo pipefail
cd "$(dirname "$0")/.."

echo "==> Applying HorizontalPodAutoscaler"
kubectl apply -f k8s/02-web-hpa.yaml

echo "==> Current HPA + pods (open a second terminal with: kubectl get hpa web -w)"
kubectl get hpa web

echo
echo "==> Generating load against the Service from inside the cluster."
echo "    This busy-loops curl against /api to drive CPU up."
echo "    Stop it with Ctrl-C when you've seen replicas climb."
echo
echo "    Watch in another terminal:"
echo "        kubectl get hpa web -w"
echo "        kubectl get pods -l app=web -w"
echo
read -rp "Press Enter to start the load generator ..."

kubectl run loadgen --image=busybox:1.36 --restart=Never --rm -it --command -- \
  /bin/sh -c "while true; do wget -q -O- http://web.default.svc.cluster.local/api >/dev/null; done"

echo
echo "==> When you stop the load, the HPA scales back down after its"
echo "    stabilization window (~30s here). Capacity follows demand."
echo
echo "Next: ./scripts/06-stateful.sh"
