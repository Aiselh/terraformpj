variable "region" {
  description = "AWS region (the exam asks for us-east-1)"
  type        = string
  default     = "us-east-1"
}

variable "aws_endpoint" {
  description = "Where the AWS API answers: Floci on this machine"
  type        = string
  default     = "http://localhost:4566"
}

variable "instance_type" {
  description = "Instance size; t3.micro is enough for Docker"
  type        = string
  default     = "t3.micro"
}

variable "ami_id" {
  description = "Ubuntu 24.04. On Floci this ID maps to an ubuntu:24.04 container image"
  type        = string
  default     = "ami-ubuntu2404-amd64"
}

variable "public_key_path" {
  description = "Public half of the SSH key, uploaded to AWS"
  type        = string
  default     = "~/.ssh/builder_key.pub"
}

variable "private_key_path" {
  description = "Private half of the SSH key; stays on this machine, only its location is output"
  type        = string
  default     = "~/.ssh/builder_key"
}

variable "allowed_cidr" {
  description = "Who may reach SSH and the app port"
  type        = string
  default     = "0.0.0.0/0"
}

variable "app_port" {
  description = "The application's port (domainops-web listens on 5001)"
  type        = number
  default     = 5001
}