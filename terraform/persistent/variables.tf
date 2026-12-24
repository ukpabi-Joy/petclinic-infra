variable "region" {
  description = "AWS region."
  type        = string
  default     = "eu-north-1"
}

variable "services" {
  description = "Microservices that each get an ECR repository."
  type        = list(string)
  default = [
    "config-server",
    "discovery-server",
    "api-gateway",
    "customers-service",
    "visits-service",
    "vets-service",
    "genai-service",
    "admin-server",
  ]
}

variable "images_to_keep" {
  description = "How many images to keep per repository."
  type        = number
  default     = 10
}

variable "github_repo" {
  description = "GitHub repo (owner/name) allowed to push images, e.g. ukpabi-Joy/spring-petclinic-microservices. Empty skips the pipeline role."
  type        = string
  default     = ""
}
