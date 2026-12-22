#!/usr/bin/env bash
# Tells Argo CD to deploy the app from Git. Run after scripts/install-addons.sh.
set -euo pipefail
cd "$(dirname "$0")/.."

# The namespace and the Grafana login secret are created here, not in Git.
kubectl create namespace petclinic-dev --dry-run=client -o yaml | kubectl apply -f -
if ! kubectl get secret grafana-admin -n petclinic-dev >/dev/null 2>&1; then
  kubectl create secret generic grafana-admin -n petclinic-dev \
    --from-literal=password="$(openssl rand -base64 18 | tr -d '/+=')"
fi

kubectl apply -f argocd/petclinic-dev.yaml

echo "Watch it sync:"
echo "  kubectl get application -n argocd petclinic-dev"
echo "  kubectl get pods -n petclinic-dev -w"
echo "Grafana login (user: admin):"
echo "  kubectl get secret grafana-admin -n petclinic-dev -o jsonpath='{.data.password}' | base64 -d; echo"
echo "Open Grafana:  kubectl port-forward svc/grafana-server -n petclinic-dev 3000:3000  ->  http://localhost:3000"
