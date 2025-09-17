# ECSprint CI/CD (EC2 + Terraform + GitHub Actions)

An example CI/CD pipeline project that provisions an EC2 instance via Terraform and continuously deploys a simple Node.js application.

## Architecture Components

- Terraform: Provisions EC2, Security Group, IAM Role, Key Pair
- EC2: Amazon Linux 2023, Node.js 18, application managed by a systemd service
- GitHub Actions Workflow: Build/Test -> Terraform Plan -> Apply + Deploy
- Update over SSH using rsync & npm install

## Directory Layout

```
terraform/         # Infrastructure as Code definitions
	providers.tf
	variables.tf
	main.tf
	outputs.tf
	user_data.sh
app/               # Example Node.js application
	package.json
	src/index.js
scripts/
	deploy.sh        # Deployment script (rsync + systemd restart)
	configure-ec2.sh # Optional manual bootstrap
.github/workflows/
	ci-cd.yml        # CI/CD pipeline
```

## Prerequisites

- Terraform >= 1.6
- AWS account and credentials (for GitHub Actions)
- An SSH key on your local machine (`~/.ssh/id_rsa.pub`) or alternative path

## Local Terraform Usage

```
cd terraform
terraform init
terraform plan
terraform apply -auto-approve
```

Outputs:

```
terraform output ec2_public_ip
terraform output ec2_public_dns
```

## GitHub Actions Secrets

Add the following under Repository Settings > Secrets and variables > Actions:

| Secret Name            | Description                                 |
|------------------------|---------------------------------------------|
| AWS_ACCESS_KEY_ID      | AWS access key for Terraform                 |
| AWS_SECRET_ACCESS_KEY  | AWS secret key for Terraform                 |
| EC2_SSH_KEY            | Private key (PEM content) to SSH the EC2     |

Optional: Limit the IAM user to least privilege (EC2, IAM PassRole, VPC describe, etc.). Apply principle of least privilege.

## Workflow Stages

1. Build/Test: Installs Node.js dependencies and runs tests
2. Terraform Plan: Shows infrastructure changes
3. Deploy: On push to `main` -> Terraform Apply then deployment script

`deploy.sh` script:

- Copies `app/` directory to EC2 via `rsync`
- Runs `npm install --production`
- Updates port env in the existing systemd unit and restarts it

## Port & Security

Default application port: `3000` (Security Group opens 80 and 3000). For production expose only 80/443 via an ALB. Kept simple for demonstration.

## Variables (`variables.tf`)

| Name            | Description                | Default        |
|-----------------|----------------------------|----------------|
| aws_region      | AWS region                 | eu-central-1   |
| project_name    | Name prefix for resources  | ecsprint       |
| instance_type   | EC2 instance type          | t3.micro       |
| public_key_path | Path to SSH public key     | ~/.ssh/id_rsa.pub |
| app_port        | Application port           | 3000           |

Change example: `terraform apply -var="app_port=8080"`

## Systemd Service

`/etc/systemd/system/app.service` is created via user_data. After deploy:

```
sudo systemctl status app.service
sudo journalctl -u app.service -f
```

## Manual Deployment (Local)

```
./scripts/deploy.sh <EC2_PUBLIC_IP> ~/.ssh/id_rsa 3000
```

## Enhancements (Future Work)

- Add ALB and restrict ingress to 80/443
- Auto Scaling Group + Launch Template
- Blue/green deployments via CodeDeploy or AWS SSM Session Manager
- CloudWatch Logs integration
- Expand application tests (e.g. Jest)
- Use SSM Parameter Store / Secrets Manager for configuration

## Cleanup

To remove resources:

```
cd terraform
terraform destroy -auto-approve
```

## Disclaimer

This project is a minimal educational example. Additional security, observability, and automation considerations are required for production.

---
Open an issue for questions.