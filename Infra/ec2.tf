# Get a recent Amazon Linux 2 AMI (x86_64)
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# Use the default VPC (for now, unless you attach to EKS VPC later)
data "aws_vpc" "default" {
  default = true
}

data "aws_subnet_ids" "vpc_subnets" {
  vpc_id = data.aws_vpc.default.id
}

# EC2 Instance: Jenkins
resource "aws_instance" "netflix_jenkins" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = "t2.large"
  availability_zone           = var.availability_zone
  subnet_id                   = element(data.aws_subnet_ids.vpc_subnets.ids, 0)
  vpc_security_group_ids      = [aws_security_group.jenkins_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "netflix-jenkins"
    Role = "jenkins"
  }
}

resource "aws_eip" "netflix_jenkins_eip" {
  instance = aws_instance.netflix_jenkins.id
  vpc      = true
  tags = {
    Name = "eip-netflix-jenkins"
  }
}

# EC2 Instance: Observability & Monitoring
resource "aws_instance" "observability" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = "t2.medium"
  availability_zone           = var.availability_zone
  subnet_id                   = element(data.aws_subnet_ids.vpc_subnets.ids, 0)
  vpc_security_group_ids      = [aws_security_group.monitoring_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "Observability & Monitoring"
    Role = "observability"
  }
}

resource "aws_eip" "observability_eip" {
  instance = aws_instance.observability.id
  vpc      = true
  tags = {
    Name = "eip-observability"
  }
}
