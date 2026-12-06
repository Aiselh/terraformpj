## What this creates
An EC2 instance named `builder` (Ubuntu 24.04, t3.micro, us-east-1) in a public subnet of the default VPC,
an SSH key pair (public key only, the private key never enters Terraform's state), a security group
(SSH and port 5001 from `allowed_cidr`; outbound only DNS, HTTP and HTTPS), and Docker + Docker Compose installed on first boot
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

## Security
- `allowed_cidr` has no default and refuses `0.0.0.0/0`: SSH and the app port are open to one chosen range only.
- Outbound traffic is limited to DNS, HTTP and HTTPS.
- IMDSv2 is required (hop limit 1) and the root disk is encrypted.
- The SSH private key never enters Terraform's state: only the public key is uploaded.
- The backup bucket (`backup-storage/`) is versioned, encrypted and blocked from public access,
  and Terraform refuses to delete it while it holds backups.
- State, plans, `.tfvars` and keys are git-ignored. For a team, use a remote backend with encryption
  and state locking (for example S3 with `use_lockfile = true`).

## Real AWS
In `provider.tf`, delete `access_key`, `secret_key`, the three `skip_*` lines and the `endpoints` block,
log in with `aws login`, and SSH as `ubuntu@<instance_public_ip>`.


## backup-storage/ (separate stack)

Creates the S3 bucket `velero-backups` that Velero stores its backups in.
It has its own folder and its own state, so destroying the builder never touches the backups,
and `force_destroy = false` makes Terraform refuse to delete the bucket while it still holds backups.

```bash
cd backup-storage
terraform init
terraform apply
```

Floci must run with persistent storage (`FLOCI_STORAGE_MODE=persistent`, volume `floci-data:/app/data`)
and be stopped with `docker stop`, so its S3 index is saved before it shuts down.