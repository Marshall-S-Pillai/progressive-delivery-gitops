# Progressive Delivery GitOps Setup

GitOps-based progressive delivery using Argo CD + Argo Rollouts. Supports canary releases with automated analysis and rollback — essential when change volume increases due to AI agents.

## What this repo demonstrates
- Argo CD Application for continuous reconciliation from Git
- Argo Rollouts Canary strategy with analysis template
- OpenTelemetry / Prometheus metrics used for automated promotion or rollback
- Clear separation of deploy vs release (feature flags optional)
- Step-by-step installation and testing

## Repository structure
```
manifests/
  argocd/                 # Argo CD Application examples
  rollouts/               # Rollout + AnalysisTemplate
  app/                    # Sample application Deployment/Service
README.md
```

## Step-by-step setup

### 1. Prerequisites
- A Kubernetes cluster (kind, minikube, or cloud)
- kubectl configured
- Argo CD installed (or install it in the next step)
- Argo Rollouts controller installed

### 2. Install Argo CD (if needed)
```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
# Wait for pods, then access the UI and get the initial password
```

### 3. Install Argo Rollouts
```bash
kubectl create namespace argo-rollouts
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
```

### 4. Clone and apply this repo
```bash
git clone https://github.com/Marshall-S-Pillai/progressive-delivery-gitops.git
cd progressive-delivery-gitops
```

### 5. Create the Argo CD Application
```bash
kubectl apply -f manifests/argocd/application.yaml
```
Argo CD will sync the Rollout and related resources.

### 6. Deploy a new version and watch the canary
- Update the image tag in `manifests/rollouts/rollout.yaml`
- Commit and push (or let Argo CD sync)
- Watch the canary progress:
```bash
kubectl argo rollouts get rollout sample-app -n default --watch
```

### 7. Trigger analysis / rollback
The included AnalysisTemplate checks a simple success-rate metric. If the canary fails the analysis, it automatically rolls back.

### 8. Customize
- Point the AnalysisTemplate at real Prometheus metrics or OpenTelemetry data
- Add more steps (e.g., 10% → 25% → 50% → 100%)
- Integrate with feature flags (LaunchDarkly, Flagsmith, etc.)
- Add notifications on promote/rollback

## Why this matters in 2027
Higher change volume from AI agents makes progressive delivery and automated analysis critical so bad changes are caught before full rollout.

## License
MIT
