output "registry" {
  description = "ECR registry address (account and region come from the CLI)."
  value       = split("/", values(aws_ecr_repository.service)[0].repository_url)[0]
}

output "repository_urls" {
  description = "Full repository address for each service."
  value       = { for name, repo in aws_ecr_repository.service : name => repo.repository_url }
}
