locals {

  # EKS Cluster
  cluster_id                        = coalescelist(aws_eks_cluster.this[*].id, [""])[0]
  cluster_arn                       = coalescelist(aws_eks_cluster.this[*].arn, [""])[0]
  cluster_name                      = coalescelist(aws_eks_cluster.this[*].name, [""])[0]
  cluster_endpoint                  = coalescelist(aws_eks_cluster.this[*].endpoint, [""])[0]
  cluster_auth_base64               = coalescelist(aws_eks_cluster.this[*].certificate_authority[0].data, [""])[0]
  cluster_oidc_issuer_url           = flatten(concat(aws_eks_cluster.this[*].identity[*].oidc[0].issuer, [""]))[0]
  cluster_primary_security_group_id = coalescelist(aws_eks_cluster.this[*].vpc_config[0].cluster_security_group_id, [""])[0]

  cluster_security_group_id = var.cluster_create_security_group ? join("", aws_security_group.cluster.*.id) : var.cluster_security_group_id
  cluster_iam_role_name     = var.manage_cluster_iam_resources ? join("", aws_iam_role.cluster.*.name) : var.cluster_iam_role_name
  cluster_iam_role_arn      = var.manage_cluster_iam_resources ? join("", aws_iam_role.cluster.*.arn) : join("", data.aws_iam_role.custom_cluster_iam_role.*.arn)

  ec2_principal            = "ec2.${data.aws_partition.current.dns_suffix}"
  sts_principal            = "sts.${data.aws_partition.current.dns_suffix}"
  client_id_list           = distinct(compact(concat([local.sts_principal], var.openid_connect_audiences)))
  policy_arn_prefix        = "arn:${data.aws_partition.current.partition}:iam::aws:policy"
  worker_security_group_id = var.worker_create_security_group ? join("", aws_security_group.node.*.id) : var.worker_security_group_id

  partition = data.aws_partition.current.partition ### for access entry
  workers_group_defaults = {
    subnets              = var.subnets
    asg_desired_capacity = "1" # Desired worker capacity in the autoscaling group and changing its value will not affect the autoscaling group's desired capacity because the cluster-autoscaler manages up and down scaling of the nodes. Cluster-autoscaler add nodes when pods are in pending state and remove the nodes when they are not required by modifying the desired_capacity of the autoscaling group. Although an issue exists in which if the value of the asg_min_size is changed it modifies the value of asg_desired_capacity.
    asg_max_size         = "3" # Maximum worker capacity in the autoscaling group.
    asg_min_size         = "1"
    capacity_type        = var.capacity_type
    instance_types       = var.instance_types
    disk_size            = var.disk_size
    key_name             = var.key_name 
    
  }


}