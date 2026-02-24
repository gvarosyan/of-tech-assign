variable "project_name" {
  description = "Project name used in Terraform state key prefixes"
  type        = string
  default     = "ops-test-1"
}

variable "environment" {
  description = "Environment identifier used in state bucket name"
  type        = string
  default     = "interview"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS profile name from ~/.aws/config"
  type        = string
}
