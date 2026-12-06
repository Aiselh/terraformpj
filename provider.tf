# AWS provider pointed at Floci, a local AWS emulator on http://localhost:4566.
# Dummy credentials: nothing here can reach a real AWS account.
# For real AWS: delete access_key, secret_key, the three skip_* lines and the endpoints block.
provider "aws" {
  region     = var.region
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true # don't ask AWS who we are
  skip_metadata_api_check     = true # don't look for an EC2 metadata service on this machine
  skip_requesting_account_id  = true # don't look up the account number

  endpoints {
    ec2 = var.aws_endpoint # every AWS service the code uses needs an endpoint here
  }
}