data "aws_caller_identity" "current" {}

data "terraform_remote_state" "infra" {
  backend = "s3"

  config = merge(
    {
      bucket       = "terraform-state-${var.environment}-${data.aws_caller_identity.current.account_id}-${var.region}"
      key          = "${var.project_name}/infra/terraform.tfstate"
      region       = var.region
      encrypt      = true
      use_lockfile = true
    },
    var.aws_profile != "" ? { profile = var.aws_profile } : {}
  )
}

locals {
  cluster_name = data.terraform_remote_state.infra.outputs.cluster_name

  discovery_tag                     = local.cluster_name
  karpenter_controller_role_arn     = data.terraform_remote_state.infra.outputs.karpenter_controller_role_arn
  karpenter_interruption_queue_name = data.terraform_remote_state.infra.outputs.karpenter_interruption_queue_name
  karpenter_node_role_name          = data.terraform_remote_state.infra.outputs.karpenter_node_role_name

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
