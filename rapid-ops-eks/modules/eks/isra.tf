data "tls_certificate" "cluster" {
  count = var.enable_irsa ? 1 : 0
  url   = one(aws_eks_cluster.this[*].identity[0].oidc[0].issuer)
}

resource "aws_iam_openid_connect_provider" "oidc_provider" {
  count = var.enable_irsa ? 1 : 0

  client_id_list  = local.client_id_list
  thumbprint_list = [one(data.tls_certificate.cluster[*].certificates[0].sha1_fingerprint)]
  url             = local.cluster_oidc_issuer_url

  tags = merge(
    {
      Name = "${var.cluster_name}-eks-irsa"
    },
    var.tags
  )
}
