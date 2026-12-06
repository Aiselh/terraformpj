# AWS provider pointed at Floci (local AWS emulator). Dummy credentials: nothing reaches real AWS.
provider "aws" {
  region     = var.region
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true # Floci serves buckets as localhost:4566/<bucket>, not <bucket>.localhost

  endpoints {
    s3 = var.aws_endpoint
  }
}