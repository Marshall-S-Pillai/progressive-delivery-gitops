#!/bin/bash
set -e

echo "=== Installing Argo CD ==="
kubectl create namespace argocd || true
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl wait --for=condition=Ready pods --all -n argocd --timeout=300s || true

echo "=== Installing Argo Rollouts ==="
kubectl create namespace argo-rollouts || true
kubectl apply -n argo-rollouts -f https://github.com/argoproj/argo-rollouts/releases/latest/download/install.yaml
kubectl wait --for=condition=Ready pods --all -n argo-rollouts --timeout=180s || true

echo "=== Done ==="
echo "Next: get Argo CD password and port-forward"
echo "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d && echo"
echo "kubectl port-forward svc/argocd-server -n argocd 8080:443"
