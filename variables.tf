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
  description = "Who may reach SSH and the app port, as one CIDR range, e.g. your own IP as x.x.x.x/32"
  type        = string
  # No default on purpose: whoever runs this must decide who gets in

  validation {
    condition     = can(cidrhost(var.allowed_cidr, 0))
    error_message = "allowed_cidr must be a valid CIDR range, for example 203.0.113.5/32."
  }

  validation {
    condition     = var.allowed_cidr != "0.0.0.0/0"
    error_message = "Opening SSH to the whole internet (0.0.0.0/0) is not allowed: use your own IP as x.x.x.x/32."
  }
}



variable "app_port" {
  description = "The application's port (domainops-web listens on 5001)"
  type        = number
  default     = 5001
}

# ---- Bonus: Kubernetes (K3s) + Argo CD on the instance ----

variable "install_kubernetes" {
  description = "true = K3s + Argo CD + the gitopspj bootstrap (needs t3.medium or bigger); false = Docker only"
  type        = bool
  default     = false
}

variable "k3s_version" {
  description = "Pinned K3s release"
  type        = string
  default     = "v1.36.7+k3s1"
}

variable "argocd_version" {
  description = "Pinned Argo CD release (the same as on minikube)"
  type        = string
  default     = "v3.6.3"
}

variable "gitops_repo" {
  description = "Public GitHub repository Argo CD builds the cluster from, as owner/name"
  type        = string
  default     = "Aiselh/gitopspj"
}

variable "gitops_revision" {
  description = "Branch of gitopspj the cluster follows"
  type        = string
  default     = "main"
}

variable "gitops_bootstrap_files" {

  description = "Files in gitopspj applied once at boot, in this order; Argo CD takes over after that"
  type        = list(string)
  default = [
    "projects/default.yaml",
    "projects/apps.yaml",
    "projects/platform.yaml",
    "ApplicationSet/systems-manifests.yaml",
    "clusters/k3s-builder/platform-apps.yaml", # Headlamp (shared) + this cluster's own Velero
    # "platform/apps/headlamp.yaml",  # now arrives through clusters/k3s-builder/platform-apps.yaml
    # "platform/apps/velero.yaml",  # left out: its settings reach Floci at minikube's address
  ]
}