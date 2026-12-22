#!/usr/bin/env bash
# Writes k8s/overlays/dev/kustomization.yaml using the ECR registry from the
# persistent Terraform stack. Usage: scripts/render-overlay.sh [image-tag]
set -euo pipefail
cd "$(dirname "$0")/.."

REGISTRY="$(terraform -chdir=terraform/persistent output -raw registry)"
TAG="${1:-latest}"

{
  cat <<EOT
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: petclinic-dev
resources:
  - namespace.yaml
  - ../../base
images:
EOT
  for svc in config-server discovery-server api-gateway customers-service visits-service vets-service admin-server; do
    cat <<EOT
  - name: ${svc}
    newName: ${REGISTRY}/spring-petclinic-${svc}
    newTag: ${TAG}
EOT
  done
} > k8s/overlays/dev/kustomization.yaml

echo "Wrote k8s/overlays/dev/kustomization.yaml (registry: ${REGISTRY}, tag: ${TAG})"
