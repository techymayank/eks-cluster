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
  value = try(module.vpc[0].private_subnets,null)
}

output "public_subnet" {
  value = try(module.vpc[0].public_subnets,null)
}

output "vpc_id" {
  value = try(module.vpc[0].vpc_id,null)
}

output "vpc_cidr_block" {
  value = try(module.vpc[0].vpc_cidr_block,null)
}

output "private_subnets_cidr_blocks" {
  value = try(module.vpc[0].private_subnets_cidr_blocks,null)
}

output "public_subnets_cidr_blocks" {
  value = try(module.vpc[0].public_subnets_cidr_blocks,null)
}

output "private_data_subnets" {
  value = try(module.vpc[0].private_data_subnets,null)
}

output "private_data_subnets_cidr_blocks" {
  value = try(module.vpc[0].private_data_subnets_cidr_blocks,null)
}

output "private_file_pem" {
  value = try(module.vpc[0].private_file_pem,null)
  sensitive = true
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

output "bastion_instance_id" {
  value = try(module.vpc[0].bastion_instance_id,null)
}

output "bastion_public_ip" {
  value = try(module.vpc[0].bastion_public_ip,null)
}

output "bastion_private_ip" {
  value = try(module.vpc[0].bastion_private_ip,null)
}

output "public_subnet_cidrs" {
  value = local.public_subnet_cidrs
}

output "private_subnet_cidrs" {
  value = local.private_subnet_cidrs
}

output "private_data_subnet_cidrs" {
  value = local.private_data_subnet_cidrs
}



