output "netflix_jenkins_public_ip" {
  description = "Public Elastic IP for the netflix-jenkins instance"
  value       = aws_eip.netflix_jenkins_eip.public_ip
}

output "observability_public_ip" {
  description = "Public Elastic IP for the observability instance"
  value       = aws_eip.observability_eip.public_ip
}

output "eks_cluster_name" {
  value = module.eks.cluster_id
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_kubeconfig_certificate_authority_data" {
  value = module.eks.cluster_certificate_authority_data
}
