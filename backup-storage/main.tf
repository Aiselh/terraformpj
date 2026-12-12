# One bucket per Terraform workspace: "default" keeps the original name (minikube's bucket);
# any other workspace gets its own, e.g. workspace "k3s" -> velero-backups-k3s
locals {
  bucket_name = terraform.workspace == "default" ? var.bucket_name : "${var.bucket_name}-${terraform.workspace}"
}
# Bucket where Velero stores Kubernetes backups.
# Lives in its own folder and state, so destroying the builder instance never touches the backups.
resource "aws_s3_bucket" "velero" {
  bucket        = local.bucket_name
  force_destroy = false # refuse to delete the bucket while it still holds backups

  tags = {
    Name    = local.bucket_name
    Purpose = "velero-backups"
  }
}

# Keep old versions: a deleted or overwritten backup can still be recovered (mistakes, ransomware)
resource "aws_s3_bucket_versioning" "velero" {
  bucket = aws_s3_bucket.velero.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Encrypt every object at rest: backups contain Kubernetes Secrets
resource "aws_s3_bucket_server_side_encryption_configuration" "velero" {
  bucket = aws_s3_bucket.velero.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Never public, whatever an ACL or bucket policy might say later
resource "aws_s3_bucket_public_access_block" "velero" {
  bucket                  = aws_s3_bucket.velero.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}