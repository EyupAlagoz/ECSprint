#!/usr/bin/env bash
set -euo pipefail

APP_DIR=/opt/app
REPO_DIR=$(pwd)

if ! command -v rsync >/dev/null 2>&1; then
  echo "rsync required" >&2
  exit 1
fi

# Usage: ./scripts/deploy.sh <EC2_HOST> <SSH_KEY_PATH> [APP_PORT]
EC2_HOST=${1:-}
SSH_KEY=${2:-}
APP_PORT=${3:-3000}

if [ -z "$EC2_HOST" ] || [ -z "$SSH_KEY" ]; then
  echo "Usage: $0 <ec2-host> <ssh-key> [app-port]" >&2
  exit 1
fi

SSH_OPTS="-o StrictHostKeyChecking=no"

echo "Syncing application files..."
rsync -avz -e "ssh -i $SSH_KEY $SSH_OPTS" app/ ec2-user@"$EC2_HOST":/tmp/app/

ssh -i "$SSH_KEY" $SSH_OPTS ec2-user@"$EC2_HOST" bash -s <<EOF
set -e
sudo mkdir -p $APP_DIR
sudo rsync -a /tmp/app/ $APP_DIR/
cd $APP_DIR
sudo npm install --production
# Update systemd unit if exists
if [ -f /etc/systemd/system/app.service ]; then
  sudo sed -i "s/^Environment=PORT=.*/Environment=PORT=$APP_PORT/" /etc/systemd/system/app.service
  sudo systemctl daemon-reload
  sudo systemctl restart app.service
else
  echo "Systemd unit not found" >&2
fi
EOF

echo "Deployment completed."
