# We'll use the official module - it will create the EKS control plane, node IAM, security groups etc.
# Using module source from the Terraform Registry.

module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  # pin a version if you want reproducible behavior. Example version:
  version = "18.14.0"

  cluster_name    = var.cluster_name
  cluster_version = "1.27" # adjust if you prefer another supported k8s version

  # Let the module create a VPC for the cluster (recommended for clean separation)
  # If you prefer to use the default VPC, set `create_vpc = false` and pass vpc_id/subnets.
  create_vpc = true

  # Basic VPC settings created by module (optional - default CIDR will be used if not set)
  vpc_cidr = "10.0.0.0/16"

  # Worker node groups (managed)
  manage_aws_auth = true

  # Managed node groups map
  managed_node_groups = {
    "${var.node_group_1_name}" = {
      desired_capacity = 1
      min_size         = 1
      max_size         = 1
      instance_types   = ["t3.medium"]
      # You can customize disk_size, additional_tags, etc.
    }

    "${var.node_group_2_name}" = {
      desired_capacity = 1
      min_size         = 1
      max_size         = 1
      instance_types   = ["c5a.large"]
    }
  }

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}
