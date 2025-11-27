# This file is used to create the S3 bucket and DynamoDB table for the Terraform backend.
# It should be applied once before initializing the backend.
#
# 1. Run `terraform init`
# 2. Run `terraform apply` to create the resources.
# 3. Comment out the content of this file.
# 4. Configure the backend in `backend.tf`.
# 5. Run `terraform init` again to migrate the state to the S3 backend.



resource "aws_s3_bucket" "terraform_state" {
  bucket = var.s3_bucket_name

  versioning {
    enabled = true
  }

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }

#  block_public_acls       = true
#  block_public_policy     = true
#  ignore_public_acls      = true
#  restrict_public_buckets = true
}

resource "aws_dynamodb_table" "terraform_lock" {
  name           = var.dynamodb_table_name
  read_capacity  = 1
  write_capacity = 1
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }
}
