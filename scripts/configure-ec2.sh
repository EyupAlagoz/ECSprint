#!/usr/bin/env bash
set -euo pipefail

# Run this manually if you create a plain EC2 without user_data
sudo yum update -y
curl -fsSL https://rpm.nodesource.com/setup_18.x | sudo bash -
sudo yum install -y nodejs git

sudo systemctl enable app.service || true
