#!/usr/bin/env bash
# Installs in-cluster add-ons. Run after "terraform apply".
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/versions.env"
: "${ARGOCD_VERSION:?Set ARGOCD_VERSION in scripts/versions.env}"
: "${METRICS_SERVER_VERSION:?Set METRICS_SERVER_VERSION in scripts/versions.env}"

cd "$SCRIPT_DIR/../terraform/main"
CLUSTER="$(terraform output -raw cluster_name)"
REGION="$(terraform output -raw region)"
VPC_ID="$(terraform output -raw vpc_id)"
ROLE_ARN="$(terraform output -raw lbc_role_arn)"
LBC_VERSION="$(terraform output -raw lbc_version)"

aws eks update-kubeconfig --region "$REGION" --name "$CLUSTER"

echo "==> AWS Load Balancer Controller $LBC_VERSION"
helm repo add eks https://aws.github.io/eks-charts >/dev/null 2>&1 || true
helm repo update eks
kubectl create serviceaccount aws-load-balancer-controller -n kube-system \
  --dry-run=client -o yaml | kubectl apply -f -
kubectl annotate serviceaccount aws-load-balancer-controller -n kube-system \
  eks.amazonaws.com/role-arn="$ROLE_ARN" --overwrite
# Note: "helm upgrade" does not update CRDs, so on a chart version change
# apply the new CRDs first (see the controller docs).
helm upgrade --install aws-load-balancer-controller eks/aws-load-balancer-controller \
  -n kube-system --version "$LBC_VERSION" \
  --set clusterName="$CLUSTER" \
  --set region="$REGION" \
  --set vpcId="$VPC_ID" \
  --set serviceAccount.create=false \
  --set serviceAccount.name=aws-load-balancer-controller \
  --wait

echo "==> metrics-server $METRICS_SERVER_VERSION"
kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/download/${METRICS_SERVER_VERSION}/components.yaml"
kubectl rollout status deployment/metrics-server -n kube-system --timeout=180s

echo "==> Argo CD $ARGOCD_VERSION"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl rollout status deployment/argocd-server -n argocd --timeout=300s

echo
echo "NEXT STEP: run scripts/deploy-app.sh (nothing is deployed yet)."
echo
echo "Done. Argo CD admin password:"
echo "  kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo"
echo "Open the UI (leave running):"
echo "  kubectl port-forward svc/argocd-server -n argocd 8443:443   then https://localhost:8443"
