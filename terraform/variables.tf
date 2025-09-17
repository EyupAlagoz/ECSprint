variable "aws_region" {
  type        = string
  description = "AWS region to deploy resources"
  default     = "eu-central-1"
}

variable "project_name" {
  type        = string
  description = "Name prefix for all resources"
  default     = "ecsprint"
}

variable "instance_type" {
  type        = string
  description = "EC2 instance type"
  default     = "t3.micro"
}

variable "public_key_path" {
  type        = string
  description = "Path to your public SSH key to allow GitHub Actions deploy access"
  default     = "~/.ssh/id_rsa.pub"
}

variable "app_port" {
  type        = number
  description = "Application listening port"
  default     = 3000
}
