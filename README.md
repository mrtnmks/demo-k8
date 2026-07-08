# Kubernetes Benefits — Live Demo on Rancher Desktop
- ./scripts/00-setup.sh 
- ./scripts/01-build.sh
- ./scripts/02-deploy.sh
- ./scripts/03-selfheal.sh
- ./scripts/04-rollout.sh
- ./scripts/05-autoscale.sh
- ./scripts/06-stateful.sh
- ./scripts/99-cleanup.sh

- kubectl proxy --port=8001 -> http://localhost:8001/api/v1/namespaces/default/services/web:80/proxy/
