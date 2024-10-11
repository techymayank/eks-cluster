module "vpc" {
  source               = "../modules/vpc"
  count                = var.vpc_id == "" ? 1 : 0
  name                 = "${var.environment}-${var.project_name}"
  cidr_block           = var.cidr_block
  enable_dns_support   = var.enable_dns_support
  enable_dns_hostnames = var.enable_dns_hostnames
  tags = merge(
    local.common_tags,
    {
      "kubernetes.io/cluster/${local.eks_cluster_name}"     = "shared"
      "k8s.io/cluster-autoscaler/${local.eks_cluster_name}" = "owned"
      "k8s.io/cluster-autoscaler/enabled"                   = "true"
    },
  )
  azs             = local.selected_azs
  private_subnets = local.private_subnet_cidrs
  public_subnets  = local.public_subnet_cidrs
  private_subnet_tags = {
    "kubernetes.io/cluster/${local.eks_cluster_name}" = "owned"
    "kubernetes.io/role/internal-elb"                 = "1"
  }
  public_subnet_tags = {
    "kubernetes.io/role/elb" = "1"
  }
  enable_nat_gateway = var.enable_nat_gateway
  vpc_id             = var.vpc_id
}

module "eks" {
  count  = var.create_eks == true ? 1 : 0
  source = "../modules/eks"
  vpc_id = var.vpc_id != "" ? var.vpc_id : module.vpc[0].vpc_id
  # name            = "${var.environment}-${var.project_name}"
  depends_on      = [module.vpc]
  cluster_name    = local.eks_cluster_name
  cluster_version = "1.30"
  subnets         = module.vpc[0].private_subnets
  enable_irsa     = true
  tags = merge(
    local.common_tags,
    {
      "kubernetes.io/cluster/${local.eks_cluster_name}"     = "shared"
      "k8s.io/cluster-autoscaler/${local.eks_cluster_name}" = "owned"
      "k8s.io/cluster-autoscaler/enabled"                   = "true"
    },
  )
  # create_module_eks = var.create_eks

}

module "autoscale" {
  source = "../modules/autoscaling"
  # depends_on      = [module.eks[0]]
  cluster_name    = local.eks_cluster_name
  cluster_id     = module.eks[0].cluster_id
  cluster_identity_oidc_issuer_arn = module.eks[0].cluster_identity_oidc_issuer_arn
  cluster_identity_oidc_issuer = module.eks[0].cluster_oidc_issuer_url
  aws_region                       = data.aws_region.current.name
}

data "aws_region" "current" {}

