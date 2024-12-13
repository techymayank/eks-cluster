variable "helm_chart_name" {
  type        = string
  default     = "nginx-ingress"
  description = "AWS Nginx ingress Controller Helm chart name."
}

variable "helm_chart_release_name" {
  type        = string
  default     = "nginx-ingress"
  description = "AWS Nginx ingress Controller Helm chart release name."
}

variable "helm_chart_repo" {
  type        = string
  default     = "oci://ghcr.io/nginxinc/charts/"
  description = "AWS Nginx ingress Controller Helm repository name."
}

variable "create_namespace" {
  type        = bool
  default     = true
  description = "Whether to create Kubernetes namespace with name defined by `namespace`."
}

variable "namespace" {
  type        = string
  default     = "nginx-ingress"
  description = "AWS Nginx ingress Helm chart namespace which the service will be created."
}

variable "ssl_cert" {
  type    = string
  #default = "arn:aws:acm:us-east-1:282194132368:certificate/79121129-4270-46f3-bedf-16646a82d20a"
  default = ""
}

variable "aws_region" {
  description = "Region in which AWS Resources to be created"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  type        = string
  description = "The name of the cluster."
}

variable "public_subnet" {
    type = list(string)
    default     = []

}