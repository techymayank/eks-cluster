# variable "access_key" {
#   description = "The AWS access key for the AWS provider"
#   type        = string
# }

# variable "secret_key" {
#   description = "The AWS secret key for the AWS provider"
#   type        = string
#   sensitive   = true
# }

variable "aws_profile" {
  default = "deployment"
}

variable "project_name" {
  description = "The AWS secret key for the AWS provider"
  type        = string
}

variable "region" {
  description = "The AWS region to deploy resources in"
  type        = string
}

variable "cidr_block" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.9.0.0/16"
}

variable "enable_dhcp_options" {
  description = "Enable creation of DHCP Options"
  type        = bool
  default     = true
}

variable "enable_dns_support" {
  description = "Enable DNS support in the VPC"
  type        = string
  default     = true
}

variable "enable_dns_hostnames" {
  description = "Enable DNS hostnames in the VPC"
  type        = string
  default     = true
}


variable "environment" {
  description = "pls provide the environment"
  type        = string
}

# variable "azs" {
#   description = "A list of availability zones names or ids in the region"
#   type        = list(string)
#   default     = ["us-west-2a", "us-west-2b", "us-west-2c"]
# }

data "aws_availability_zones" "available" {
  state = "available"
}

variable "azs" {
  description = "A list of the first three availability zones in the region"
  type        = list(string)
  default     = slice(data.aws_availability_zones.available.names, 0, 3)
}

variable "public_subnet_tags" {
  description = "Additional tags for the public subnets"
  type        = map(string)
  default     = {}
}

variable "private_subnet_tags" {
  description = "Additional tags for the private subnets"
  type        = map(string)
  default     = {}
}

variable "public_subnets" {
  description = "A list of public subnets inside the VPC"
  type        = list(string)
  default     = []
}

variable "private_subnets" {
  description = "A list of private subnets inside the VPC"
  type        = list(string)
  default     = []
}

variable "enable_nat_gateway" {
  description = "Should be true if you want to provision NAT Gateways for each of your private networks"
  type        = bool
  default     = true
}

variable "az_count" {
  description = "Number of availability zones to use"
  type        = number
  default     = 3
}

variable "vpc_id" {
  description = "use vpc id to check if vpc present or not"
  type        = string
  default     = ""
}

variable "create_eks" {
  description = "create eks or not"
  type        = bool
  default     = false
}

variable "create_autoscale" {
  description = "create autoscaling  or not"
  type        = bool
  default     = false
}

variable "create_loadbalancer_controller" {
  description = "create loadbalancer or not"
  type        = bool
  default     = false
}

variable "create_ingress_controller" {
  description = "create ingress nginx controller or not"
  type        = bool
  default     = false

}
variable "create_datadog" {
  description = "create datadog or not"
  type        = bool
  default     = false
}

variable "create_rds" {
  description = "create rds or not"
  type        = bool
  default     = true
}

variable "create_kafka" {
  description = "create kafka or not"
  type        = bool
  default     = false
}

variable "create_elastic_cache" {
  description = "create elastic_cache or not"
  type        = bool
  default     = false
}


variable "key_name" {
  description = "key name for the pem file"
  type        = string
  default     = "my_key"
}

variable "instance_type" {
  description = "The type of instance to create"
  type        = string
  default     = "t2.small"
}

variable "ami_id" {
  description = "The ID of the AMI to use for the instance"
  type        = string
  default     = "ami-03972092c42e8c0ca" # Example AMI, change to your desired AMI
}

variable "instance_user_name" {
  description = "Instance User Name"
  type        = string
  default     = "ubuntu"
}


################################################################################
# create Datadog
################################################################################


# variable "secret_id" {
#   description = "secret id for datadog"
#   type        = string
#   default     = "arn:aws:secretsmanager:us-west-2:282194132368:secret:datadog-SBFTpt"
# }

variable "datadog_api_key" {
description = "datadog_api_key"
type        = string
default     = "896def95986ce6069032849a17fa289b"
}

variable "datadog_app_key" {
description = "datadog_app_key"
type        =  string
default     = "549e9512816509ad91fc0fd9743e23bf8048a9af"
}
################################################################################
# create RDS
################################################################################

variable "rds_instances" {
  description = "Map of RDS instance configurations"
  type = map(object({
    identifier        = string
    allocated_storage = number
    instance_class    = string
    engine            = string
    engine_version    = string
    username          = string
    password          = string
  }))
  default = {
  "db_instance_1" = {
    identifier        = "admin"
    allocated_storage = 100
    instance_class    = "db.t3.micro"
    engine            = "postgres"
    engine_version    = "16.4"
    username          = "postgres"
    password          = "pprKKDrSKcRlyiBjjcjk"
  },
  # "db_instance_2" = {
  #   identifier        = "xstrela-user"
  #   allocated_storage = 100
  #   instance_class    = "db.t3.micro"
  #   engine            = "postgres"
  #   engine_version    = "16.4"
  #   username          = "postgres"
  #   password          = "LkrFTDrSKcRlyiBjjhfs"
  # },
  # "db_instance_3" = {
  #   identifier        = "xstrela-quest-mech-srv"
  #   allocated_storage = 100
  #   instance_class    = "db.t3.micro"
  #   engine            = "postgres"
  #   engine_version    = "16.4"
  #   username          = "postgres"
  #   password          = "LkrFTDrSKcRlyiBjjhfs"
  # },
  # "db_instance_4" = {
  #   identifier        = "xstrela-game"
  #   allocated_storage = 100
  #   instance_class    = "db.t3.micro"
  #   engine            = "postgres"
  #   engine_version    = "16.4"
  #   username          = "postgres"
  #   password          = "LkrFTDrSKcRlyiBjjhfs"
  # },
  # "db_instance_5" = {
  #   identifier        = "xstrela-launchpad"
  #   allocated_storage = 100
  #   instance_class    = "db.t3.micro"
  #   engine            = "postgres"
  #   engine_version    = "16.4"
  #   username          = "postgres"
  #   password          = "LkrFTDrSKcRlyiBjjhfs"
  # },
  # "db_instance_6" = {
  #   identifier        = "xstrela-cron-rust"
  #   allocated_storage = 100
  #   instance_class    = "db.t3.micro"
  #   engine            = "postgres"
  #   engine_version    = "16.4"
  #   username          = "postgres"
  #   password          = "LkrFTDrSKcRlyiBjjhfs"
  # },
  # "db_instance_7" = {
  #   identifier        = "xstrela-web-carosuel"
  #   allocated_storage = 100
  #   instance_class    = "db.t3.micro"
  #   engine            = "postgres"
  #   engine_version    = "16.4"
  #   username          = "postgres"
  #   password          = "LkrFTDrSKcRlyiBjjhfs"
  # }
  }
} 

################################################################################
# create elastic_cache
################################################################################
variable "engine_version" {
  description = "Version number of the cache engine to be used. If not set, defaults to the latest version"
  type        = string
  default     = "7.1"
}

variable "replication_group_id" {
  description = "Replication group identifier. When `create_replication_group` is set to `true`, this is the ID assigned to the replication group created. When `create_replication_group` is set to `false`, this is the ID of an externally created replication group"
  type        = string
  default     = null
}
variable "node_type" {
  description = "The instance class used. For Memcached, changing this value will re-create the resource"
  type        = string
  default     = "cache.t4g.small"
}

variable "auth_token" {
  description = "The password used to access a password protected server. Can be specified only if `transit_encryption_enabled = true`"
  type        = string
  default     = "abcdefghijklmnopqrs"
}


################################################################################
# create kafka
################################################################################

variable "kafka_version" {
  description = "Specify the desired Kafka software version"
  type        = string
  default     =  "3.6.0"
}


variable "broker_instance_type" {
  type        = string
  description = "The instance type to use for the Kafka brokers"
  default = "kafka.t3.small"
}