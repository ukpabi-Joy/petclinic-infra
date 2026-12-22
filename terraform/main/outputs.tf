output "cluster_name" {
  value = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.main.endpoint
}

output "kubeconfig_command" {
  description = "Run this to point kubectl at the cluster."
  value       = "aws eks update-kubeconfig --region ${var.region} --name ${aws_eks_cluster.main.name}"
}

output "oidc_provider_arn" {
  description = "Used by the IAM roles of in-cluster add-ons (IRSA)."
  value       = aws_iam_openid_connect_provider.eks.arn
}

output "region" {
  value = var.region
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "lbc_role_arn" {
  value = aws_iam_role.lbc.arn
}

output "lbc_version" {
  value = local.lbc_version
}
