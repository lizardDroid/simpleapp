# ECS Terraform Stack

This project contains a Terraform stack to deploy a web application on AWS using ECS, ALB, CloudFront, and ECR.

## Features

- **ECS Cluster**: Manages the containers.
- **Application Load Balancer (ALB)**: Distributes traffic to the ECS tasks.
- **CloudFront**: Acts as a CDN for the web application.
- **ECR**: Stores the Docker images.
- **S3 Backend**: The Terraform state is stored in a protected S3 bucket.

## Usage

1.  **Configure Backend**:
    *   Review and update the variables in `s3_backend_setup.tf` if needed.
    *   Run the following commands to create the S3 bucket and DynamoDB table for the backend:
        ```bash
        terraform init
        terraform apply
        ```
    *   After the resources are created, comment out the content of `s3_backend_setup.tf`.
    *   Uncomment the content of `backend.tf` and update the bucket name if you changed it.
    *   Run `terraform init` again. This will migrate the state to the S3 backend.

2.  **Deploy Infrastructure**:
    *   Review and update the variables in `variables.tf` as needed.
    *   Run the following commands to deploy the infrastructure:
        ```bash
        terraform plan
        terraform apply
        ```

3.  **Cleanup**:
    *   To destroy the infrastructure, run:
        ```bash
        terraform destroy
        ```
    *   To delete the S3 bucket and DynamoDB table, uncomment the content of `s3_backend_setup.tf` and run `terraform destroy`.

## Outputs

The following outputs will be displayed after a successful deployment:

-   `ecr_repository_url`: The URL of the ECR repository.
-   `alb_dns_name`: The DNS name of the ALB.
-   `cloudfront_domain_name`: The domain name of the CloudFront distribution.
-   `cloudfront_hosted_zone_id`: The hosted zone ID of the CloudFront distribution.
