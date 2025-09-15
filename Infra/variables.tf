variable "aws_region" {
  description = "AWS region to deploy to"
  type        = string
  default     = "eu-central-1"
}

variable "availability_zone" {
  description = "Availability zone for EC2 instances"
  type        = string
  default     = "eu-central-1b"
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
  default     = "observability-eks"
}

variable "node_group_1_name" {
  type        = string
  default     = "ng-t3-medium"
}

variable "node_group_2_name" {
  type        = string
  default     = "ng-c5a-large"
}
