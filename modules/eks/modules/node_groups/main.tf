resource "aws_eks_node_group" "ng1" {

  # Required
  cluster_name  = var.cluster_name
  node_role_arn = var.default_iam_role_arn
  subnet_ids    = var.workers_group_defaults["subnets"]

  scaling_config {
    min_size     = var.workers_group_defaults["asg_min_size"]
    max_size     = var.workers_group_defaults["asg_max_size"]
    desired_size = var.workers_group_defaults["asg_desired_capacity"]
  }

  # Optional
  node_group_name        = "${var.cluster_name}-ng1" 
  ami_type        = var.ami_id != "" ? null : var.ami_type
  release_version = var.ami_id != "" ? null : var.use_latest_ami_release_version ? local.latest_ami_release_version : var.ami_release_version
  # version         = var.ami_id != "" ? null : var.cluster_version
  capacity_type        = var.workers_group_defaults["capacity_type"]
  disk_size            = var.workers_group_defaults["disk_size"]
  force_update_version = var.force_update_version
  instance_types = var.workers_group_defaults["instance_types"]  #? null : var.instance_types   ---- need to chck and update 


#   dynamic "remote_access" {
#   for_each = var.remote_access.ec2_ssh_key != "" ? [var.remote_access] : []
#   content {
#     ec2_ssh_key               = remote_access.value.ec2_ssh_key
#     source_security_group_ids = length(remote_access.value.source_security_group_ids) > 0 ? remote_access.value.source_security_group_ids : [var.worker_security_group_id]
#   }
# }
dynamic "remote_access" {
 for_each = var.workers_group_defaults.key_name != "" ? [1] : []
 content {
   ec2_ssh_key = var.workers_group_defaults.key_name
   source_security_group_ids = []
 }
}

   dynamic "taint" {
    for_each = var.kubernetes_taints
    content {
      key    = taint.value["key"]
      value  = taint.value["value"]
      effect = taint.value["effect"]
    }
  }

  dynamic "update_config" {
    for_each = length(var.update_config) > 0 ? [var.update_config] : []

    content {
      max_unavailable_percentage = try(update_config.value.max_unavailable_percentage, null)
      max_unavailable            = try(update_config.value.max_unavailable, null)
    }
  }

  dynamic "timeouts" {
    for_each = var.node_group_terraform_timeouts
    content {
      create = timeouts.value["create"]
      update = timeouts.value["update"]
      delete = timeouts.value["delete"]
    }
  }


  lifecycle {
    create_before_destroy = true
    ignore_changes = [
      scaling_config[0].desired_size,
    ]
  }

  tags = merge(
    var.tags,                                    # Merging the variable 'tags' (can be empty or populated)
    local.autoscaler_enabled_tags,               # Adding autoscaler tags
    { Name = "${var.cluster_name}-ng1"  }  # Node group name tag
  )
}
