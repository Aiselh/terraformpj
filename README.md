## What this creates
An EC2 instance named `builder` (Ubuntu 24.04, t3.micro, us-east-1) in a public subnet of the default VPC,
an SSH key pair (public key only, the private key never enters Terraform's state), a security group
(SSH and port 5001 from `allowed_cidr`, all outbound), and Docker + Docker Compose installed on first boot
through user data (`install-docker.sh`).

## Run it (locally, with Floci)
```bash
docker run -d --name floci -u root -p 4566:4566 -p 9169:9169 -v /var/run/docker.sock:/var/run/docker.sock floci/floci:2.6.0
ssh-keygen -t ed25519 -f ~/.ssh/builder_key
echo "allowed_cidr = \"$(curl -s https://checkip.amazonaws.com)/32\"" > terraform.tfvars
terraform init && terraform apply
```
On Floci, instances are containers: SSH is published on localhost:2200-2299 and you log in as root.
Security group rules are stored but not enforced.

## Real AWS
In `provider.tf`, delete `access_key`, `secret_key`, the three `skip_*` lines and the `endpoints` block,
log in with `aws login`, and SSH as `ubuntu@<instance_public_ip>`.