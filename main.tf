data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "map-public-ip-on-launch" # public subnet: instances get a public IP automatically
    values = ["true"]
  }
}

# Only the PUBLIC half of your ssh-keygen key goes to AWS (and into Terraform's state)
resource "aws_key_pair" "builder" {
  key_name   = "builder-key"
  public_key = file(pathexpand(var.public_key_path))
}

# Firewall for the instance: SSH and the app port in, everything out
resource "aws_security_group" "builder" {
  name        = "builder-sg"
  description = "SSH and the app port for the builder instance"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  ingress {
    description = "Application (domainops-web)"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = [var.allowed_cidr]
  }

  egress {
    description = "All outbound: package downloads and image pulls"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "builder-sg" }
}

# The instance named "builder"; install-docker.sh runs on first boot (user data)
resource "aws_instance" "builder" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = sort(data.aws_subnets.public.ids)[0]
  vpc_security_group_ids      = [aws_security_group.builder.id]
  key_name                    = aws_key_pair.builder.key_name
  user_data                   = file("${path.module}/install-docker.sh")
  user_data_replace_on_change = true # a changed script means a new instance, so the script really runs

  tags = { Name = "builder" }
}