
resource "aws_security_group" "jenkins_sg" {
  name        = "jenkins-sg"
  description = "Allow application traffic only from ALB"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "Application port from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  ingress {
    description     = "ssh"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "application-ec2-sg"
  }
}

resource "aws_instance" "jenkins_main" {
  ami           = "ami-0f75e7e22e1d1354b"
  instance_type = "t3.micro"

  subnet_id = data.aws_subnet.default.id
  vpc_security_group_ids = [aws_security_group.jenkins_sg.id]

  tags = {
    name = "jenkins"
    type = "main"
  }
}

# Agent
resource "aws_security_group" "jenkins_sg_agent" {
  name        = "jenkins-sg-agent"
  description = "Security groupp for tha agent allow ony ssh from master"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description     = "ssh"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.jenkins_sg.id]
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "application-ec2-sg"
  }
}



resource "aws_instance" "jenkins_agent" {
  ami           = data.aws_ami.linux_aws.id
  instance_type = "t3.nano"

  subnet_id = data.aws_subnet.default.id
  vpc_security_group_ids = [aws_security_group.jenkins_sg_agent.id]

  tags = {
    name = "jenkins"
    type = "agent"
  }
}

resource "aws_volume_attachment" "att_agent" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.agent_ebs.id
  instance_id = aws_instance.jenkins_agent.id
}

resource "aws_ebs_volume" "agent_ebs" {
  type = "gp2"
  size              = 4
  availability_zone = data.aws_subnet.default.availability_zone
  encrypted = true

  tags = {
    Name = "agent"
  }
}
