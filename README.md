# Progressive Delivery GitOps (Argo CD + Argo Rollouts)

Complete from-scratch guide for running progressive delivery (canary) on an **EC2 instance with minikube**.

This setup demonstrates:
- GitOps with Argo CD
- Canary progressive delivery with Argo Rollouts
- Automated analysis and rollback
- Suitable for higher change volume (2027-style DevOps with AI agents)

## Repository Structure
```
manifests/
  argocd/                 # Argo CD Application
  rollouts/               # Rollout, Service, AnalysisTemplate
scripts/
  install-argo.sh         # Helper install script
README.md
```

---

## Prerequisites (Your EC2 + minikube)

You already have minikube installed. Confirm it is running:

```bash
minikube status
# If not running:
minikube start
```

You also need `kubectl` configured against the minikube cluster (usually automatic after `minikube start`).

---

## Step-by-Step Setup (From Scratch)

### Step 1: Install Argo CD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait until all pods are Running
kubectl wait --for=condition=Ready pods --all -n argocd --timeout=300s
```

### Step 2: Access Argo CD UI (from your local machine or EC2)

```bash
# Get the initial admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d && echo

# Port-forward the server (run this in a separate terminal or use nohup/screen)
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Open `https://localhost:8080` (accept the self-signed certificate).  
Login: username `admin`, password from the command above.

### Step 3: Install Argo Rollouts

```bash
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml

kubectl wait --for=condition=Ready pods --all -n argo-rollouts --timeout=180s
```

### Step 4: Install the kubectl Argo Rollouts plugin (recommended)

```bash
curl -LO https://github.com/argoproj/argo-rollouts/releases/latest/download/kubectl-argo-rollouts-linux-amd64
chmod +x kubectl-argo-rollouts-linux-amd64
sudo mv kubectl-argo-rollouts-linux-amd64 /usr/local/bin/kubectl-argo-rollouts
```

### Step 5: Clone this repository

```bash
git clone https://github.com/Marshall-S-Pillai/progressive-delivery-gitops.git
cd progressive-delivery-gitops
```

### Step 6: Deploy the Argo CD Application

```bash
kubectl apply -f manifests/argocd/application.yaml
```

Argo CD will automatically sync the Rollout, Service, and AnalysisTemplate into the `default` namespace.

Check status:
```bash
kubectl get application -n argocd
kubectl get rollout,svc -n default
```

### Step 7: Watch the initial rollout

```bash
kubectl argo rollouts get rollout sample-app -n default --watch
```

### Step 8: Trigger a canary release

1. Edit the image tag in `manifests/rollouts/rollout.yaml` (e.g. change `nginx:1.25` to `nginx:1.26` or any other tag).
2. Commit and push:
   ```bash
   git add manifests/rollouts/rollout.yaml
   git commit -m "Update image to trigger canary"
   git push
   ```
3. Argo CD will detect the change and start the canary. Watch it:
   ```bash
   kubectl argo rollouts get rollout sample-app -n default --watch
   ```

### Step 9: Access the application

```bash
minikube service sample-app -n default --url
# or
kubectl port-forward svc/sample-app 8081:80
```

### Step 10: Understand the Analysis / Rollback

The AnalysisTemplate is currently a placeholder. To make analysis work with real metrics:

- Install Prometheus (or use minikube addons)
- Update `manifests/rollouts/analysis-template.yaml` to point to your Prometheus address
- The canary will automatically promote or abort based on the success condition

---

## Optional: Quick Install Script

You can also run:

```bash
bash scripts/install-argo.sh
```

---

## Customization Tips

- Add more canary steps (10% → 25% → 50% → 100%)
- Point the AnalysisTemplate at real Prometheus / OpenTelemetry metrics
- Add notifications (Slack, email) on promote or abort
- Integrate feature flags so deploy ≠ release
- Use a real application image that emits metrics

## Why this matters in 2027

With AI agents generating more changes, progressive delivery + automated analysis becomes essential to catch bad releases before they reach 100% of traffic.

## License

MIT
