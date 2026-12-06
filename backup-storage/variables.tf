variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "aws_endpoint" {
  description = "Where the AWS API answers: Floci on this machine"
  type        = string
  default     = "http://localhost:4566"
}

variable "bucket_name" {
  description = "S3 bucket that holds Velero's Kubernetes backups"
  type        = string
  default     = "velero-backups"
}