variable "cidr_block" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = ""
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

variable "name" {
  description = "Name to be used on all the resources as identifier"
  type        = string
  default     = ""
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

variable "azs" {
  description = "A list of availability zones names or ids in the region"
  type        = list(string)
  default     = []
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

variable "private_data_subnets" {
  description = "A list of private data subnets inside the VPC"
  type        = list(string)
  default     = []
}

variable "private_subnet_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "private"
}

variable "private_subnet_data_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "private-data"
}

variable "create_igw" {
  description = "Controls if an Internet Gateway is created for public subnets and the related routes that connect them."
  type        = bool
  default     = true
}

variable "igw_tags" {
  description = "Additional tags for the internet gateway"
  type        = map(string)
  default     = {}
}

variable "enable_nat_gateway" {
  description = "Should be true if you want to provision NAT Gateways for each of your private networks"
  type        = bool
  default     = false
}

variable "nat_eip_tags" {
  description = "Additional tags for the NAT EIP"
  type        = map(string)
  default     = {}
}

variable "map_public_ip_on_launch" {
  description = "Should be false if you do not want to auto-assign public IP on launch"
  type        = bool
  default     = true
}

variable "public_subnet_suffix" {
  description = "Suffix to append to private subnets name"
  type        = string
  default     = "public"
}

variable "nat_gateway_tags" {
  description = "Additional tags for the NAT gateways"
  type        = map(string)
  default     = {}
}

variable "nat_gateway_destination_cidr_block" {
  description = "Used to pass a custom destination route for private NAT Gateway. If not specified, the default 0.0.0.0/0 is used as a destination route."
  type        = string
  default     = "0.0.0.0/0"
}

variable "public_route_table_tags" {
  description = "Additional tags for the public route tables"
  type        = map(string)
  default     = {}
}

variable "private_route_table_tags" {
  description = "Additional tags for the public route tables"
  type        = map(string)
  default     = {}
}

variable "private_data_route_table_tags" {
  description = "Additional tags for the public route tables"
  type        = map(string)
  default     = {}
}

variable "vpc_id" {
  description = "use vpc id to check if vpc present or not"
  type        = string
  default     = ""
}

################################################################################
# create EC2
################################################################################

variable "create_module_ec2" {
  description = "set true or false to create ec2 or not"
  type        = bool
  default     = true
}

variable "instance_type" {
  description = "The type of instance to create"
  type        = string
   default     = "t2.micro"
}

variable "root_block_volume_size" {
  description = "Size of the root block volume"
  type        = number
  default     = 8
}

# variable "key_name" {
#   description = "key name for the pem file"
#   type        = string
#   default     = "test-backup"
# }

variable "instance_user_name" {
  description = "Instance User Name"
  type        = string
  default     = "ubuntu"
}

variable "ports" {
  description = "List of ports for ingress rules"
  type        = list(number)
  default     = [80, 443, 22]
}


variable "root_block_override" {
  description = "Whether to override the root block device settings"
  type        = bool
  default     = true
}

variable "root_block_delete_on_termination" {
  description = "Whether to delete the root block device on termination"
  type        = bool
  default     = true
}

variable "root_block_volume_type" {
  description = "Type of the root block volume"
  type        = string
  default     = "gp3"
}

variable "root_block_iops" {
  description = "IOPS for the root block volume"
  type        = number
  default     = null
}

variable "bastion_cidr_blocks" {
  description = "The CIDR blocks for ingress rules"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}
