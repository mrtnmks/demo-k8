#!/usr/bin/env bash
# 06-stateful.sh — prove data survives pod deletion via a PersistentVolume.
set -euo pipefail

echo "############################################################"
echo "# STATEFUL DEMO: data outlives the pod"
echo "############################################################"
echo

echo "==> Write a row into Postgres (running in pod db-0)."
kubectl exec -it db-0 -- psql -U postgres -d demo -c \
  "CREATE TABLE IF NOT EXISTS notes(id serial primary key, msg text, at timestamptz default now());"
kubectl exec -it db-0 -- psql -U postgres -d demo -c \
  "INSERT INTO notes(msg) VALUES ('written before the pod was deleted');"

echo
echo "==> Current rows:"
kubectl exec -it db-0 -- psql -U postgres -d demo -c "SELECT * FROM notes;"

echo
echo "==> Show the PersistentVolumeClaim backing this pod:"
kubectl get pvc -l app=db

echo
read -rp "Press Enter to DELETE the db-0 pod ..."
kubectl delete pod db-0
echo "==> Waiting for the StatefulSet to recreate db-0 (same identity, same volume)"
kubectl rollout status statefulset/db --timeout=120s

echo
echo "==> Re-reading rows from the brand-new pod:"
kubectl exec -it db-0 -- psql -U postgres -d demo -c "SELECT * FROM notes;"
echo
echo "    The row is still there. The pod was disposable; the PV was not."
echo "    That's StatefulSet + PVC giving you durable state on Kubernetes."
echo
echo "Demo complete. Tear down with: ./scripts/99-cleanup.sh"
