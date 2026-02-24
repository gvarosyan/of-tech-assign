# Terraform Assignment: EKS + Karpenter

## Prerequisites

- Terraform `>= 1.10`
- AWS CLI
- `kubectl`

## Required tfvars

Update `terraform/common.tfvars` (shared by bootstrap, infra, and cluster-addons):

```hcl
project_name = "<project-name>"
environment  = "<env-name>"
region       = "<aws-region>"
aws_profile  = "<aws-profile>"
```

Update `terraform/infra/terraform.tfvars` (infra-only):

```hcl
cluster_name       = "<eks-cluster-name>"
eks_version        = "1.35"

bootstrap_instance_type = "t3.small"
bootstrap_desired_size  = 1
bootstrap_min_size      = 1
bootstrap_max_size      = 2
```

`terraform/cluster-addons/terraform.tfvars` is optional for stage-specific overrides.

## Deploy

From repo root:

```bash
./terraform/scripts/apply-all.sh
```

This creates state backend (S3), VPC, EKS, Karpenter, and AMD64/ARM64 Spot node pools.

## Stages

1. `bootstrap`
Creates account-level prerequisites: Terraform state bucket and Spot service-linked role.
2. `infra`
Creates AWS infrastructure: VPC, EKS, and Karpenter AWS resources.
3. `cluster-addons`
Installs in-cluster resources: Karpenter Helm releases, `EC2NodeClass`, and `NodePool`s.

For `infra` updates:

```bash
terraform -chdir=terraform/infra init -backend-config=backend.hcl
terraform -chdir=terraform/infra apply -var-file=../common.tfvars -var-file=terraform.tfvars
bash -lc "$(terraform -chdir=terraform/infra output -raw configure_kubectl)"
```

For `cluster-addons` updates:

```bash
terraform -chdir=terraform/cluster-addons init -backend-config=backend.hcl
terraform -chdir=terraform/cluster-addons apply -var-file=../common.tfvars
```

## Destroy

From repo root:

```bash
./terraform/scripts/destroy-all.sh
```

This destroys cluster-addons resources, infra resources, and bootstrap resources (including state bucket).

## Schedule Workloads On AMD64 vs ARM64

Add `nodeSelector` and matching `tolerations` in your Deployment:

AMD64:

```yaml
spec:
  template:
    spec:
      nodeSelector:
        kubernetes.io/arch: amd64
        workload-arch: amd64
      tolerations:
        - key: workload-arch
          operator: Equal
          value: amd64
          effect: NoSchedule
```

ARM64 (Graviton):

```yaml
spec:
  template:
    spec:
      nodeSelector:
        kubernetes.io/arch: arm64
        workload-arch: arm64
      tolerations:
        - key: workload-arch
          operator: Equal
          value: arm64
          effect: NoSchedule
```

Ready-to-run examples:

```bash
kubectl apply -f terraform/manifests/workload-amd64.yaml
kubectl apply -f terraform/manifests/workload-arm64.yaml
```
