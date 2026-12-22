#!/usr/bin/env bash
# Tells Argo CD to deploy the app from Git. Run after scripts/install-addons.sh.
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f argocd/petclinic-dev.yaml
echo "Watch it sync:"
echo "  kubectl get application -n argocd petclinic-dev"
echo "  kubectl get pods -n petclinic-dev -w"
