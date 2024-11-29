resource "aws_security_group" "this" {

  name        = "${var.environment}-${var.project_name}-kafka-sg"
  description = "Allow inbound traffic from the security groups"
  vpc_id      = var.vpc_id
  tags = merge(
    var.tags,
    {
      "Name" = "${var.environment}-${var.project_name}-msk-security-group" # Custom naming in tags
    },
  )
}

resource "aws_security_group_rule" "ingress_security_groups" {
  count = length(var.security_group_ids) > 0 ? 1 : 0

  description              = "Allow inbound traffic from existing Security Groups"
  type                     = "ingress"
  from_port                = var.kafka_port
  to_port                  = var.kafka_port
  protocol                 = "tcp"
  source_security_group_id = var.security_group_ids[count.index]
  security_group_id        = join("", aws_security_group.this[*].id)
}

resource "aws_security_group_rule" "ingress_cidr_blocks" {
  count = length(var.vpc_cidr_block) > 0 ? 1 : 0

  description       = "Allow inbound traffic from CIDR blocks"
  type              = "ingress"
  from_port         = var.kafka_port
  to_port           = var.kafka_port
  protocol          = "tcp"
  cidr_blocks       = var.vpc_cidr_block
  security_group_id = join("", aws_security_group.this[*].id)
}

resource "aws_security_group_rule" "egress" {
  description       = "Allow all egress traffic"
  type              = "egress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = join("", aws_security_group.this[*].id)
}