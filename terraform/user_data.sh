#!/bin/bash
set -euo pipefail

yum update -y
# Install Node.js 18
curl -fsSL https://rpm.nodesource.com/setup_18.x | bash -
yum install -y nodejs git

# Create app directory
mkdir -p /opt/app
cd /opt/app

cat > /etc/systemd/system/app.service <<'EOF'
[Unit]
Description=Node App
After=network.target

[Service]
Type=simple
WorkingDirectory=/opt/app
ExecStart=/usr/bin/node /opt/app/src/index.js
Restart=always
RestartSec=5
User=root
Environment=PORT=${APP_PORT}

[Install]
WantedBy=multi-user.target
EOF

# Placeholder app file until deployment
mkdir -p src
cat > src/index.js <<'APP'
const http = require('http');
const port = process.env.PORT || 3000;
const server = http.createServer((req,res)=>{res.writeHead(200);res.end('Bootstrapped instance placeholder');});
server.listen(port, ()=> console.log('Server running on '+port));
APP

export APP_PORT="${app_port}"

systemctl daemon-reload
systemctl enable app.service
systemctl start app.service
