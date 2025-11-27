# This file configures the Terraform backend.
# Uncomment the content of this file after creating the S3 bucket and DynamoDB table
# by applying the `s3_backend_setup.tf` file.

# terraform {
#   backend "s3" {
#     bucket         = "ecs-terraform-stack-state"
#     key            = "terraform.tfstate"
#     region         = "us-east-1"
#     dynamodb_table = "ecs-terraform-stack-lock"
#     encrypt        = true
#   }
# }
