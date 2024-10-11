##### node group iam role ########
resource "aws_iam_role" "workers" {
  count = var.manage_worker_iam_resources  ? 1 : 0

  name_prefix           = var.workers_role_name != "" ? null : "${local.cluster_name}-"
  name                  = var.workers_role_name != "" ? var.workers_role_name : null
  assume_role_policy    = data.aws_iam_policy_document.workers_assume_role_policy.json
  permissions_boundary  = var.permissions_boundary
  path                  = var.iam_path
  force_detach_policies = true

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ng_worker_policy" {
  count      = var.create_ng_role ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       =  aws_iam_role.workers[0].name
}

resource "aws_iam_role_policy_attachment" "ng_cni_policy" {
  count      = var.create_ng_role ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.workers[0].name
}

resource "aws_iam_role_policy_attachment" "ng_registry_policy" {
  count      = var.create_ng_role ? 1 : 0
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.workers[0].name
}