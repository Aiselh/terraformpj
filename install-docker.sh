#!/bin/bash
# Installs Docker Engine and the Docker Compose plugin on first boot (Ubuntu).
# Works on a real EC2 instance (systemd) and on Floci, whose instances are containers without systemd.
set -euxo pipefail
exec > >(tee -a /var/log/install-docker.log) 2>&1   # keep a log you can read over SSH

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
. /etc/os-release
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${VERSION_CODENAME} stable" \
  > /etc/apt/sources.list.d/docker.list
apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Let the normal login user run docker without sudo (ubuntu on real EC2; on Floci you log in as root)
if id ubuntu >/dev/null 2>&1; then usermod -aG docker ubuntu; fi

# Start Docker: through systemd on a real VM, directly where there is no systemd (Floci)
if [ -d /run/systemd/system ]; then
  systemctl enable --now docker
else
  nohup dockerd > /var/log/dockerd.log 2>&1 &
fi

# Wait until Docker answers, then record the versions in the log
for i in $(seq 1 30); do docker info >/dev/null 2>&1 && break; sleep 1; done
docker --version
docker compose version
echo "docker-install-done"
