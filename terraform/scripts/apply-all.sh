#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/../.."

terraform -chdir=terraform/bootstrap init
terraform -chdir=terraform/bootstrap apply -var-file=../common.tfvars

BACKEND_BUCKET="$(terraform -chdir=terraform/bootstrap output -raw state_bucket)"
BACKEND_REGION="$(terraform -chdir=terraform/bootstrap output -raw state_region)"
BACKEND_PROFILE="$(terraform -chdir=terraform/bootstrap output -raw aws_profile)"
INFRA_KEY="$(terraform -chdir=terraform/bootstrap output -raw infra_state_key)"
CLUSTER_ADDONS_KEY="$(terraform -chdir=terraform/bootstrap output -raw cluster_addons_state_key)"

cat > terraform/infra/backend.hcl <<EOF
bucket       = "${BACKEND_BUCKET}"
key          = "${INFRA_KEY}"
region       = "${BACKEND_REGION}"
profile      = "${BACKEND_PROFILE}"
encrypt      = true
use_lockfile = true
EOF

cat > terraform/cluster-addons/backend.hcl <<EOF
bucket       = "${BACKEND_BUCKET}"
key          = "${CLUSTER_ADDONS_KEY}"
region       = "${BACKEND_REGION}"
profile      = "${BACKEND_PROFILE}"
encrypt      = true
use_lockfile = true
EOF

terraform -chdir=terraform/infra init -reconfigure -backend-config=backend.hcl
terraform -chdir=terraform/infra apply -var-file=../common.tfvars -var-file=terraform.tfvars

bash -lc "$(terraform -chdir=terraform/infra output -raw configure_kubectl)"
kubectl get nodes

terraform -chdir=terraform/cluster-addons init -reconfigure -backend-config=backend.hcl
terraform -chdir=terraform/cluster-addons apply -var-file=../common.tfvars
