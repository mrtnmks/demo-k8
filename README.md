# Demo Kubernetes Application

This guide walks through the complete lifecycle of the demo Kubernetes application, from building the images to testing Kubernetes features such as self-healing, rolling updates, autoscaling, and persistent storage.

## Prerequisites

- Rancher Desktop installed and running
- Git
- Docker (provided by Rancher Desktop)
- `kubectl`

## 1. Clone the Repository

```bash
git clone https://github.com/mrtnmks/demo-k8.git
cd demo-k8
```

---

## 2. Verify the Environment

Ensure Rancher Desktop is running correctly and all required tools are available.

```bash
./scripts/00-setup.sh
```

---

## 3. Build the Application Images

Build both application versions locally:

- **v1** – Teal
- **v2** – Green

```bash
./scripts/01-build.sh
```

---

## 4. Deploy to Kubernetes

Deploy the application, service, and PostgreSQL database (StatefulSet).

```bash
./scripts/02-deploy.sh
```

Start the Kubernetes proxy:

```bash
kubectl proxy --port=8001
```

Open your browser:

```
http://localhost:8001/api/v1/namespaces/default/services/web:80/proxy/
```

### What to Observe

- The page refreshes automatically every second.
- Notice that the displayed Pod name changes over time.
- This demonstrates how the Kubernetes Service load-balances requests across multiple Pods.

---

## 5. Test Self-Healing

Simulate application or infrastructure failures.

```bash
./scripts/03-selfheal.sh
```

The script demonstrates Kubernetes self-healing by:

- deleting a Pod, or
- forcefully terminating the application process inside a container.

Observe how Kubernetes automatically recreates the failed Pod.

---

## 6. Perform a Zero-Downtime Rolling Update

Upgrade the application from **v1 (teal)** to **v2 (green)**.

```bash
./scripts/04-rollout.sh
```

### Rollback

Press **Enter** in the script terminal at any time to immediately roll back to **v1**.

---

## 7. Test Horizontal Pod Autoscaling (HPA)

Deploy the Horizontal Pod Autoscaler and generate CPU load.

```bash
./scripts/05-autoscale.sh
```

When prompted, press **Enter** to begin the load test.

### What to Observe

Kubernetes automatically:

- increases the number of application Pods under high CPU load
- scales them back down once the load decreases

---

## 8. Verify Database Persistence

Test that application data survives Pod recreation using a StatefulSet and PersistentVolumeClaim (PVC).

```bash
./scripts/06-stateful.sh
```

The script:

1. Writes a row into PostgreSQL.
2. Deletes the `db-0` Pod.
3. Waits for Kubernetes to recreate it.
4. Reads the previously stored row.

The data remains intact, demonstrating persistent storage.

---

# Cleanup

When you're finished, remove all Kubernetes resources.

```bash
./scripts/99-cleanup.sh
```

### Optional: Remove Local Docker Images

```bash
docker rmi demo-k8:v1 demo-k8:v2
```
