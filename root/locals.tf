locals {
  common_tags = tomap({
    "project"     = var.project_name,
    "environment" = var.environment
  })
  eks_cluster_name = "${var.environment}-${var.project_name}-eks"

  azs =  slice(data.aws_availability_zones.available.names, 0, 3)
  selected_azs         = slice(local.azs, 0, var.az_count)
  # existing_az_count    = length(local.selected_azs)
  num_public_subnets       = length(slice(local.azs, 0, var.az_count))
  num_private_subnets      = length(slice(local.azs, 0, var.az_count))
  num_private_data_subnets = length(slice(local.azs, 0, var.az_count)) # Adjust if using specific AZs

  # Total CIDR count
  cidr_count = local.num_public_subnets + local.num_private_subnets + local.num_private_data_subnets

  # Calculate subnet bits for splitting the CIDR block
  subnet_bits = ceil(log(local.cidr_count, 2))
  public_subnet_cidrs       = [for netnumber in range(0, local.num_public_subnets) : cidrsubnet(var.cidr_block, local.subnet_bits, netnumber)]
  private_subnet_cidrs      = [for netnumber in range(local.num_public_subnets, local.num_public_subnets + local.num_private_subnets) : cidrsubnet(var.cidr_block, local.subnet_bits, netnumber)]
  private_data_subnet_cidrs = [for netnumber in range(local.num_public_subnets + local.num_private_subnets, local.cidr_count) : cidrsubnet(var.cidr_block, local.subnet_bits, netnumber)]
}