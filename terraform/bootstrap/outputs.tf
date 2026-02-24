output "state_bucket" {
  description = "S3 bucket for Terraform remote state"
  value       = aws_s3_bucket.terraform_state.id
}

output "infra_state_key" {
  description = "Remote state key for infra stage"
  value       = local.infra_state_key
}

output "cluster_addons_state_key" {
  description = "Remote state key for cluster-addons"
  value       = local.cluster_addons_state_key
}

output "state_region" {
  description = "Remote state bucket region"
  value       = var.region
}

output "aws_profile" {
  description = "AWS profile used for backend configuration"
  value       = var.aws_profile
}
