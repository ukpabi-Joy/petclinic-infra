variable "region" {
  type    = string
  default = "eu-north-1"
}

variable "cluster_name" {
  type    = string
  default = "petclinic-eks-dev"
}

variable "kubernetes_version" {
  description = "Newest versions in standard support only. Check: aws eks describe-cluster-versions"
  type        = string
  default     = "1.36"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "az_count" {
  description = "EKS needs at least 2 availability zones."
  type        = number
  default     = 2
}

# Free Plan accounts may only launch free-tier-eligible types (check with:
# aws ec2 describe-instance-types --filters Name=free-tier-eligible,Values=true).
variable "node_instance_type" {
  type    = string
  default = "m7i-flex.large"
}

variable "node_desired" {
  type    = number
  default = 2
}

variable "node_min" {
  type    = number
  default = 2
}

variable "node_max" {
  type    = number
  default = 3
}
