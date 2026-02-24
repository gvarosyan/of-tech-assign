variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "Optional AWS profile name from ~/.aws/config"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Project tag used for all resources and state key prefix"
  type        = string
  default     = "ops-test-1"
}

variable "environment" {
  description = "Environment tag used to infer default state bucket name"
  type        = string
  default     = "interview"
}
