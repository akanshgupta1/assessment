output "kubeconfig" {
  value = module.eks.cluster_certificate_authority_data
  sensitive = true
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
