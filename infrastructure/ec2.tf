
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

  root_block_device {
    volume_size = 8
    volume_type = "gp2"
    encrypted = true
  }

  user_data = <<-EOF
    #!/bin/bash

    sudo yum update -y

    # Install repo
    sudo wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/rpm-stable/jenkins.repo
    sudo rpm --import https://pkg.jenkins.io/rpm-stable/jenkins.io-2026.key
    sudo yum upgrade

    # Install java
    sudo yum install java-25-amazon-corretto -y
    
    # Make the tmp 1gb
    sudo mount -o remount,size=2G /tmp

    sudo yum install jenkins -y
    sudo systemctl enable jenkins

    sudo rm -rf /var/lib/jenkins

    sudo bash -c 'echo "UUID=e09560fb-562e-4db0-bdf6-df4cc71f8cd8       /mnt/disk2      xfs     defaults        0       1" >> /etc/fstab'
    sudo mkdir -p /mnt/disk2
    sudo mount -a

    sudo chmod 755 /mnt/disk2
    sudo chown -R jenkins:jenkins /mnt/disk2/jenkins
    sudo ln -s /mnt/disk2/jenkins /var/lib/jenkins

    sudo systemctl start jenkins

    sudo ln -s /mnt/disk2/.ssh ~/.ssh
  EOF


  tags = {
    name = "jenkins"
    type = "main"
  }
}

resource "aws_volume_attachment" "att_agent_main" {
  device_name = "/dev/sdh"
  volume_id   = aws_ebs_volume.agent_ebs_main.id
  instance_id = aws_instance.jenkins_main.id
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

  private_ip = "172.31.43.28"

  root_block_device {
    volume_size = 8
    volume_type = "gp2"
    encrypted = true
  }


  user_data = <<-EOF
    #!/bin/bash

    # Create temporary 2GB swap memory
    sudo fallocate -l 2G /swapfile
    sudo chmod 600 /swapfile
    sudo mkswap /swapfile
    sudo swapon /swapfile

    sudo yum update -y

    # Install Packages
    sudo yum install java-25-amazon-corretto git -y

    # Remove temporary swap memory
    sudo swapoff /swapfile
    sudo rm -f /swapfile

    # Make the tmp 1gb
    sudo mount -o remount,size=2G /tmp


    sudo bash -c 'echo "UUID=1ab08e30-61dc-4051-9a79-62a667c72a9e       /mnt/disk2     ext4    defaults        0       1" >> /etc/fstab'
    sudo mkdir -p /mnt/disk2
    sudo mount -a

    sudo adduser jenkins
    sudo mkdir -p /home/jenkins

    sudo chmod 755 /mnt/disk2

    sudo ln -s /mnt/disk2/.ssh /home/jenkins/.ssh
  EOF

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

