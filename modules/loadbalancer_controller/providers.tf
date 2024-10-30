terraform {
  required_version = ">= 1.2.0"
  required_providers {
     kubectl = {
      source  = "gavinbunney/kubectl"
      version = "~> 1.14.0"
    }
  }
}

# provider "kubectl" {
#   load_config_file       = false
#   host                   = try(module.eks[0].cluster_endpoint,"")
#   exec {
#     api_version = "client.authentication.k8s.io/v1beta1"
#     command     = "aws"
#     # This requires the awscli to be installed locally where Terraform is executed
#     args = ["eks", "get-token", "--cluster-name", local.eks_cluster_name]
#   cluster_ca_certificate =  try(base64decode(module.eks[0].cluster_certificate_authority_data),null)
# }