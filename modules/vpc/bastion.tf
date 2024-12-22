resource "aws_security_group" "sg" {
  count = var.create_module_ec2 ? 1 : 0  
  name        =  "${var.name}-bastion-security-group"
  vpc_id      =  var.vpc_id == "" ? aws_vpc.vpc[0].id : var.vpc_id

  dynamic "ingress" {
    for_each = var.ports
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = var.bastion_cidr_blocks
    } 
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "tls_private_key" "pk" {
  count = var.create_module_ec2 ? 1 : 0
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "kp" {
  count = var.create_module_ec2 ? 1 : 0
  key_name   = var.name   # Create a "myKey" to AWS!!
  public_key = tls_private_key.pk[0].public_key_openssh
}
resource "local_file" "ssh_key" {
  count = var.create_module_ec2 ? 1 : 0
  filename = "${var.name}.pem"
  content = tls_private_key.pk[0].private_key_pem
}


data "aws_ami" "ubuntu" {
  count = var.instance_user_name=="ubuntu" ? 1 : 0
  most_recent = true
  # owners      = ["xxxxxx"]  # Canonical's AWS account ID
  owners      = ["amazon"]

  filter {
  name   = "name"
  values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04*"]
  }

  filter {
  name   = "virtualization-type"
  values = ["hvm"]
  }
  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
  filter {
  name   = "root-device-type"
  values = ["ebs"]
  }
  filter {
  name   = "block-device-mapping.volume-type"
  values = ["gp3"]
  }
  filter {
  name   = "state"
  values = ["available"]
  }
  filter {
  name   = "block-device-mapping.volume-size"
  values = [8]
  }
  }

data "aws_ami" "al2" {
  count = var.instance_user_name=="ec2-user" ? 1 : 0
  most_recent      = true
  owners           = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-kernel-6.1-x86_64"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  filter {
  name   = "block-device-mapping.volume-type"
  values = ["gp3"]
  }
  filter {
  name   = "block-device-mapping.volume-size"
  values = [8]
  }

  filter {
  name   = "state"
  values = ["available"]
  }

}

resource "aws_instance" "e1" {
  count = var.create_module_ec2 ? 1 : 0  
  ami           = var.instance_user_name == "ubuntu" ? data.aws_ami.ubuntu[count.index].id : data.aws_ami.al2[count.index].id
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public[0].id
  key_name        = var.name
  vpc_security_group_ids =  [aws_security_group.sg[0].id]
  associate_public_ip_address = true

  dynamic "root_block_device" {
    for_each = var.root_block_override ? [1] : []
    content {
      delete_on_termination = var.root_block_delete_on_termination
      encrypted             = true
      iops                  = var.root_block_volume_type == "gp3" ? null : var.root_block_iops
      volume_size           = var.root_block_volume_size
      volume_type           = var.root_block_volume_type
   }
  }
 tags = merge(
    { "Name" = "${var.name}-bastion" },
    var.tags)
    depends_on = [aws_vpc.vpc]

}

