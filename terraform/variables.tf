variable "region" {
  description = "AWS region"
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Name of the project"
  default     = "ecs-terraform-stack"
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for Terraform state"
  default     = "ecs-terraform-stack-state"
}

variable "dynamodb_table_name" {
  description = "Name of the DynamoDB table for state locking"
  default     = "ecs-terraform-stack-lock"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnets" {
  description = "List of public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "private_subnets" {
  description = "List of private subnets"
  type        = list(string)
  default     = ["10.0.3.0/24", "10.0.4.0/24"]
}

variable "container_image" {
  description = "Docker image for the ECS task"
  default     = "nginx:latest"
}

variable "container_port" {
  description = "Port the container is listening on"
  default     = 3000
}

variable "app_count" {
    description = "Number of docker containers to run"
    default = 2
}
