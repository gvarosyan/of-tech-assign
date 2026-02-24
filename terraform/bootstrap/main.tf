data "aws_caller_identity" "current" {}

locals {
  state_bucket_name        = "terraform-state-${var.environment}-${data.aws_caller_identity.current.account_id}-${var.region}"
  infra_state_key          = "${var.project_name}/infra/terraform.tfstate"
  cluster_addons_state_key = "${var.project_name}/cluster-addons/terraform.tfstate"
}

resource "aws_s3_bucket" "terraform_state" {
  bucket        = local.state_bucket_name
  force_destroy = true

  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Ensure Spot service-linked role exists. This is account-level and idempotent.
resource "terraform_data" "spot_service_linked_role" {
  provisioner "local-exec" {
    command = <<-EOT
      set -e
      if aws --profile ${var.aws_profile} iam get-role --role-name AWSServiceRoleForEC2Spot >/dev/null 2>&1; then
        echo "AWSServiceRoleForEC2Spot already exists"
      else
        aws --profile ${var.aws_profile} iam create-service-linked-role --aws-service-name spot.amazonaws.com >/dev/null
        echo "Created AWSServiceRoleForEC2Spot"
      fi
    EOT
  }
}
