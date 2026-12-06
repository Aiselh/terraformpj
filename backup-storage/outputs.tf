output "bucket_name" {
  description = "Bucket for Velero's backup storage location"
  value       = aws_s3_bucket.velero.bucket
}

output "s3_url_from_minikube" {
  description = "How pods in minikube reach Floci's S3 (host.minikube.internal = your machine, seen from the cluster)"
  value       = "http://host.minikube.internal:4566"
}