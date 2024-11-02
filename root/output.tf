# output "instance_id" {
#   value = module.ec2.instance_id
# }

# output "public_ip" {
#   value = module.ec2.public_ip
# }

# output "private_key_path" {
#   value = module.ec2.private_key_path
# }

output "private_subnet" {
  value = module.vpc[0].private_subnets
}

output "vpc_id" {
  value = module.vpc[0].vpc_id
}

output "cluster_id" {
  value = try(module.eks[0].cluster_id, null)
}

output "cluster_oidc_issuer_url" {
  value = try(module.eks[0].cluster_oidc_issuer_url, null)
}

output "cluster_identity_oidc_issuer_arn" {
  value = try(module.eks[0].cluster_identity_oidc_issuer_arn, null)
}




