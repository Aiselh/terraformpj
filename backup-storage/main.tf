# Bucket where Velero stores Kubernetes backups.
# Lives in its own folder and state, so destroying the builder instance never touches the backups.
resource "aws_s3_bucket" "velero" {
  bucket        = var.bucket_name
  force_destroy = false # refuse to delete the bucket while it still holds backups

  tags = {
    Name    = var.bucket_name
    Purpose = "velero-backups"
  }
}