#!/usr/bin/env bash
# Safe end-of-session teardown: remove the app (and its load balancer) first,
# then destroy the main stack. ECR images and the state bucket are kept.
set -euo pipefail
cd "$(dirname "$0")/.."
REGION="$(terraform -chdir=terraform/main output -raw region)"

echo "==> Removing the app (deletes the Ingress and its load balancer)"
kubectl delete application petclinic-dev -n argocd --ignore-not-found --wait=true --timeout=300s

echo "==> Waiting for load balancers to disappear"
n=1
for i in $(seq 1 30); do
  n=$(aws elbv2 describe-load-balancers --region "$REGION" \
        --query "length(LoadBalancers[?starts_with(LoadBalancerName,'k8s-')])" --output text)
  [ "$n" = "0" ] && break
  echo "  $n load balancer(s) still present; waiting 10s"
  sleep 10
done
[ "$n" = "0" ] || { echo "A load balancer still exists. Do not destroy yet."; exit 1; }

echo "==> terraform destroy (main stack)"
terraform -chdir=terraform/main destroy
