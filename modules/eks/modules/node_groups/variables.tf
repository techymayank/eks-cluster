variable "cluster_name" {
  description = "Name of parent cluster"
  type        = string
  default     = ""
}

variable "cluster_version" {
  description = "clsuer version"
  type        = string
  default     = ""
}

variable "cluster_endpoint" {
  description = "Endpoint of parent cluster"
  type        = string
  default     = ""
}

variable "cluster_auth_base64" {
  description = "Base64 encoded CA of parent cluster"
  type        = string
  default     = ""
}

variable "default_iam_role_arn" {
  description = "ARN of the default IAM worker role to use if one is not specified in `var.node_groups` or `var.node_groups_defaults`"
  type        = string
  default     = ""
}

variable "workers_group_defaults" {
  description = "Workers group defaults from parent"
  type        = any
  default     = {}
}

variable "worker_security_group_id" {
  description = "If provided, all workers will be attached to this security group. If not given, a security group will be created with necessary ingress/egress to work with the EKS cluster."
  type        = string
  default     = ""
}

# variable "worker_additional_security_group_ids" {
#   description = "A list of additional security group ids to attach to worker instances"
#   type        = list(string)
#   default     = []
# }


variable "node_groups_defaults" {
  description = "map of maps of node groups to create. See \"`node_groups` and `node_groups_defaults` keys\" section in README.md for more details"
  type        = any
  default     = {}
}

variable "node_groups" {
  description = "Map of maps of `eks_node_groups` to create. See \"`node_groups` and `node_groups_defaults` keys\" section in README.md for more details"
  type        = any
  default     = {}
}

variable "ebs_optimized_not_supported" {
  description = "List of instance types that do not support EBS optimization"
  type        = list(string)
  default     = []
}

variable "ami_type" {
  type        = string
  description = <<-EOT
    Type of Amazon Machine Image (AMI) associated with the EKS Node Group.
    Defaults to `AL2_x86_64`. Valid values: `AL2_x86_64, AL2_x86_64_GPU, AL2_ARM_64, CUSTOM, BOTTLEROCKET_ARM_64, BOTTLEROCKET_x86_64, BOTTLEROCKET_ARM_64_NVIDIA, BOTTLEROCKET_x86_64_NVIDIA, WINDOWS_CORE_2019_x86_64, WINDOWS_FULL_2019_x86_64, WINDOWS_CORE_2022_x86_64, WINDOWS_FULL_2022_x86_64, AL2023_x86_64_STANDARD, AL2023_ARM_64_STANDARD`.
    EOT
  default     = "AL2_x86_64"
  nullable    = false
  validation {
    condition = (
      contains(["AL2_x86_64", "AL2_x86_64_GPU", "AL2_ARM_64", "CUSTOM", "BOTTLEROCKET_ARM_64", "BOTTLEROCKET_x86_64", "BOTTLEROCKET_ARM_64_NVIDIA", "BOTTLEROCKET_x86_64_NVIDIA", "WINDOWS_CORE_2019_x86_64", "WINDOWS_FULL_2019_x86_64", "WINDOWS_CORE_2022_x86_64", "WINDOWS_FULL_2022_x86_64", "AL2023_x86_64_STANDARD", "AL2023_ARM_64_STANDARD"], var.ami_type)
    )
    error_message = "Var ami_type must be one of \"AL2_x86_64\",\"AL2_x86_64_GPU\",\"AL2_ARM_64\",\"BOTTLEROCKET_ARM_64\",\"BOTTLEROCKET_x86_64\",\"BOTTLEROCKET_ARM_64_NVIDIA\",\"BOTTLEROCKET_x86_64_NVIDIA\",\"WINDOWS_CORE_2019_x86_64\",\"WINDOWS_FULL_2019_x86_64\",\"WINDOWS_CORE_2022_x86_64\",\"WINDOWS_FULL_2022_x86_64\", \"AL2023_x86_64_STANDARD\", \"AL2023_ARM_64_STANDARD\", or \"CUSTOM\"."
  }
}

variable "ami_id" {
  description = "The AMI from which to launch the instance. If not supplied, EKS will use its own default image"
  type        = string
  default     = ""
}

variable "ami_release_version" {
  type        = string
  default     = null
  description = "AMI version to use for EKS worker nodes. Leaving it to null will use latest available version"
}

variable "use_latest_ami_release_version" {
  description = "Determines whether to use the latest AMI release version for the given `ami_type` (except for `CUSTOM`). Note: `ami_type` and `cluster_version` must be supplied in order to enable this feature"
  type        = bool
  default     = true
}
variable "force_update_version" {
  description = "Force version update if existing pods are unable to be drained due to a pod disruption budget issue"
  type        = bool
  default     = null
}

# variable "ec2_ssh_key_name" {
#   type        = list(string)
#   description = "SSH key pair name to use to access the worker nodes"
#   default     = []
#   nullable    = false
# #   validation {
# #     condition = (
# #       length(var.ec2_ssh_key_name) < 3
# #     )
# #     error_message = "You may not specify more than one `ec2_ssh_key_name`."
# #   }
# }
 
 ####### security Group ############


# remote_access.tf

# variables.tf
# variable "remote_access" {
#   description = "Remote access configuration for EKS node group"
#   type = object({
#     ec2_ssh_key               = string
#     source_security_group_ids = list(string)
#   })

#   # default = {
#   #   ec2_ssh_key               = "Mayank-key"  # Default static SSH key name
#   #   source_security_group_ids = []  # Default to an empty list for security groups
#   # }
#   default = {
#     ec2_ssh_key               = ""  # Default empty string for SSH key
#     source_security_group_ids = []  # Default empty list for security group IDs
#   }
# }

variable "remote_access" {
  description = "Remote access configuration for EKS node group"
  type = object({
    ec2_ssh_key               = string
    source_security_group_ids = list(string)
  })
  default = {
    ec2_ssh_key               = "" 
    source_security_group_ids = []
  }
}


variable "kubernetes_taints" {
  type = list(object({
    key    = string
    value  = optional(string)
    effect = string
  }))
  description = <<-EOT
    List of `key`, `value`, `effect` objects representing Kubernetes taints.
    `effect` must be one of `NO_SCHEDULE`, `NO_EXECUTE`, or `PREFER_NO_SCHEDULE`.
    `key` and `effect` are required, `value` may be null.
    EOT
  default     = []
  nullable    = false
}

variable "update_config" {
  description = "Configuration block of settings for max unavailable resources during node group updates"
  type        = map(string)
  default = {
    max_unavailable_percentage = 33
    # max_unavailable = 1
  }
}

variable "node_group_terraform_timeouts" {
  type = list(object({
    create = optional(string)
    update = optional(string)
    delete = optional(string)
  }))
  description = <<-EOT
    Configuration for the Terraform [`timeouts` Configuration Block](https://www.terraform.io/docs/language/resources/syntax.html#operation-timeouts) of the node group resource.
    Leave list empty for defaults. Pass list with single object with attributes matching the `timeouts` block to configure it.
    Leave attribute values `null` to preserve individual defaults while setting others.
    EOT
  default     = []
  nullable    = false
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}

