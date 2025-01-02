module "vpc" {
  source               = "../../modules/vpc"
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
  private_data_subnets = local.private_data_subnet_cidrs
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
  source = "../../modules/eks"
  vpc_id = var.vpc_id != "" ? var.vpc_id : module.vpc[0].vpc_id
  key_name            = "${var.environment}-${var.project_name}"
  depends_on      = [module.vpc]
  cluster_name    = local.eks_cluster_name
  cluster_version = "1.31"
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
  count  = var.create_autoscale == true ? 1 : 0
  source = "../../modules/autoscaling"
  depends_on      = [module.eks[0]]
  cluster_name                     = local.eks_cluster_name
  cluster_identity_oidc_issuer_arn = try(module.eks[0].cluster_identity_oidc_issuer_arn, "")
  cluster_identity_oidc_issuer     = try(module.eks[0].cluster_oidc_issuer_url, "")
  aws_region                       = data.aws_region.current.name
}

module "nginx_ingress" {
  count  = var.create_ingress_controller == true ? 1 : 0
  source = "../../modules/nginx_ingress"
  depends_on      = [module.eks[0]]
  cluster_name                     = local.eks_cluster_name
  aws_region                       = data.aws_region.current.name
  public_subnet                    = module.vpc[0].public_subnets

}

module "datadog" {
  count  = var.create_datadog == true ? 1 : 0
  source = "../../modules/datadog"
  depends_on      = [module.eks[0]]
  # datadog_api_key = jsondecode(data.aws_secretsmanager_secret_version.datadog_keys.secret_string)["datadog_api_key"]
  # datadog_app_key = jsondecode(data.aws_secretsmanager_secret_version.datadog_keys.secret_string)["datadog_app_key"]
  datadog_api_key = var.datadog_api_key
  datadog_app_key = var.datadog_app_key

}

module "rds" {
  count  = var.create_rds == true ? 1 : 0
  source = "../../modules/rds_postgres"
  vpc_id = var.vpc_id != "" ? var.vpc_id : module.vpc[0].vpc_id
  subnet_ids    = module.vpc[0].private_data_subnets
  depends_on      = [module.vpc]
  environment   = var.environment
  project_name  = var.project_name
  rds_instances = var.rds_instances
}

module "elastic_cache" {
  count  = var.create_elastic_cache == true ? 1 : 0
  source = "../../modules/elastic_cache"
  vpc_id = var.vpc_id != "" ? var.vpc_id : module.vpc[0].vpc_id
  subnet_ids    = module.vpc[0].private_data_subnets
  depends_on      = [module.vpc]
  environment   = var.environment
  project_name  = var.project_name
  engine_version  = var.engine_version
  node_type       = var.node_type
  auth_token      = var.auth_token
}

module "kafka" {
  count  = var.create_kafka == true ? 1 : 0
  source = "../../modules/kafka"
  depends_on      = [module.vpc]
  kafka_version = var.kafka_version
  broker_instance_type = var.broker_instance_type
  environment   = var.environment
  project_name  = var.project_name
  vpc_id = var.vpc_id != "" ? var.vpc_id : module.vpc[0].vpc_id
  subnet_ids    = module.vpc[0].private_data_subnets
  # vpc_cidr_block  = module.vpc[0].vpc_cidr_block

}


data "aws_region" "current" {}

data "aws_eks_cluster_auth" "this" {
  name = local.eks_cluster_name
}

# data "aws_secretsmanager_secret_version" "datadog_keys" {
#   secret_id = var.secret_id
# }

provider "kubernetes" {
  host = try(module.eks[0].cluster_endpoint, "")
  token                  = data.aws_eks_cluster_auth.this.token
  cluster_ca_certificate = try(base64decode(module.eks[0].cluster_certificate_authority_data), null)
  # exec {
  #   api_version = "client.authentication.k8s.io/v1beta1"
  #   command     = "aws"
  #   # This requires the awscli to be installed locally where Terraform is executed
  #   args = ["eks", "get-token", "--cluster-name", local.eks_cluster_name]
  # }
  
}

provider "helm" {
  kubernetes {
    host = try(module.eks[0].cluster_endpoint, "")
    token                  = data.aws_eks_cluster_auth.this.token
    cluster_ca_certificate = try(base64decode(module.eks[0].cluster_certificate_authority_data), null)
    # exec {
    #   api_version = "client.authentication.k8s.io/v1beta1"
    #   command     = "aws"
    #   # This requires the awscli to be installed locally where Terraform is executed
    #   args = ["eks", "get-token", "--cluster-name", local.eks_cluster_name]
    # }
  }
}

provider "kubectl" {
  load_config_file       = false
  host                   = try(module.eks[0].cluster_endpoint, "")
  cluster_ca_certificate = try(base64decode(module.eks[0].cluster_certificate_authority_data), null)
  # exec {
  #   api_version = "client.authentication.k8s.io/v1beta1"
  #   command     = "aws"
  #   # This requires the awscli to be installed locally where Terraform is executed
  #   args = ["eks", "get-token", "--cluster-name", local.eks_cluster_name]
  # }
  token = data.aws_eks_cluster_auth.this.token
}


