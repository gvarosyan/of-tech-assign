variable "project_name" {
  description = "Project tag used for all resources"
  type        = string
  default     = "ops-test-1"
}

variable "environment" {
  description = "Environment tag"
  type        = string
  default     = "interview"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "ops-test-1-eks"
}

variable "eks_version" {
  description = "EKS version"
  type        = string
  default     = "1.35"
}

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

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.20.0.0/16"
}

variable "az_count" {
  description = "How many AZs to use"
  type        = number
  default     = 2
}

variable "bootstrap_instance_type" {
  description = "Small managed node group used to run core add-ons"
  type        = string
  default     = "t3.small"
}

variable "bootstrap_desired_size" {
  description = "Desired node count for bootstrap managed node group"
  type        = number
  default     = 1
}

variable "bootstrap_min_size" {
  description = "Min node count for bootstrap managed node group"
  type        = number
  default     = 1
}

variable "bootstrap_max_size" {
  description = "Max node count for bootstrap managed node group"
  type        = number
  default     = 2
}
