data "aws_ami" "linux_aws" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64*"]
  }

  filter {
    name = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


data "aws_vpc" "default" {
  default = true
}


data "aws_subnet" "default" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  
  filter {
    name = "subnet-id"
    values = ["subnet-0f11a78efe592bffe"]
  }
}

data "aws_subnets" "alb" {
  filter {
    name = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

