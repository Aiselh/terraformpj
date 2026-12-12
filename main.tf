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

# Firewall for the instance: SSH and the app port in; only DNS, HTTP and HTTPS out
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

  # AWS never filters traffic to its own DNS resolver and time service;
  # these two rules matter when the instance uses an outside DNS server
  egress {
    description = "DNS"
    from_port   = 53
    to_port     = 53
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "DNS over TCP"
    from_port   = 53
    to_port     = 53
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTP: Ubuntu package mirrors"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS: Docker repository and image pulls"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "builder-sg" }
}

# The instance named "builder"; install-docker.sh runs on first boot (user data)
resource "aws_instance" "builder" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = sort(data.aws_subnets.public.ids)[0]
  vpc_security_group_ids = [aws_security_group.builder.id]
  key_name               = aws_key_pair.builder.key_name
  # Docker only, or K3s + Argo CD + the gitopspj bootstrap when install_kubernetes = true.
  # replace() strips Windows line endings, which would break the script if an editor added them.
  user_data = var.install_kubernetes ? replace(templatefile("${path.module}/install-k3s-argocd.sh.tftpl", {
    k3s_version     = var.k3s_version
    argocd_version  = var.argocd_version
    gitops_raw_base = "https://raw.githubusercontent.com/${var.gitops_repo}/${var.gitops_revision}"
    bootstrap_files = join(" ", var.gitops_bootstrap_files)
  }), "\r", "") : file("${path.module}/install-docker.sh")
  user_data_replace_on_change = true # a changed script means a new instance, so the script really runs

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 only: a forged request can't read the instance's credentials
    http_put_response_hop_limit = 1          # metadata answers the instance itself, not containers on it
  }

  root_block_device {
    encrypted   = true # disk encrypted at rest
    volume_type = "gp3"
    volume_size = 20
  }

  tags = { Name = "builder" }

  lifecycle {
    precondition {
      condition     = !var.install_kubernetes || !contains(["t3.nano", "t3.micro", "t3.small"], var.instance_type)
      error_message = "K3s + Argo CD needs at least 4 GiB of memory: set instance_type = \"t3.medium\" or bigger."
    }
  }
}