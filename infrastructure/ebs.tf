resource "aws_ebs_volume" "agent_ebs_main" {
  type = "gp2"
  size              = 5
  availability_zone = data.aws_subnet.default.availability_zone
  encrypted = true

  tags = {
    Name = "main"
  }
}

# Agent

resource "aws_ebs_volume" "agent_ebs" {
  type = "gp2"
  size              = 4
  availability_zone = data.aws_subnet.default.availability_zone
  encrypted = true

  tags = {
    Name = "agent"
  }
}
