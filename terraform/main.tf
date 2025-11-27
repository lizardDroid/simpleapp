provider "aws" {
  region = var.region
}

#
# VPC
#
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 6.0"

  name = "${var.project_name}-vpc"
  cidr = var.vpc_cidr

  azs             = ["${var.region}a", "${var.region}b"]
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Project = var.project_name
  }
}

#
# ECR
#
module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "~> 2.0"

  repository_name = "${var.project_name}-repo"

  tags = {
    Project = var.project_name
  }
}

#
# ALB
#
module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "~> 10.0"

  name = "${var.project_name}-alb"

  load_balancer_type = "application"

  vpc_id          = module.vpc.vpc_id
  subnets  = module.vpc.public_subnets
  security_groups = [aws_security_group.lb.id]

#  listeners = [
#    {
#      port               = 80
#      protocol           = "HTTP"
#      target_group_index = 0
#    }
#  ]

   listeners = {
    http- = {
      port     = 80
      protocol = "HTTP"
    }
   }

  target_groups = [
    {
      name             = "${var.project_name}-tg"
      backend_protocol = "HTTP"
      backend_port     = var.container_port
      target_type      = "ip"
    }
  ]

  tags = {
    Project = var.project_name
  }
}

resource "aws_security_group" "lb" {
  name        = "${var.project_name}-lb-sg"
  description = "Security group for the ALB"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#
# ECS
#
module "ecs" {
  source  = "terraform-aws-modules/ecs/aws"
  version = "~> 8.0"

  cluster_name = "${var.project_name}-cluster"

  fargate_capacity_providers = {
    FARGATE = {
      default_capacity_provider_strategy = {
        weight = 100
      }
    }
  }

  service_container_definitions = {
    "${var.project_name}-service" = {
      cpu       = 256
      memory    = 512
      essential = true
      image     = var.container_image
      portMappings = [
        {
          containerPort = var.container_port
          hostPort      = var.container_port
        }
      ]
    }
  }

  services = {
    "${var.project_name}-service" = {
      # Fargate
      launch_type      = "FARGATE"
      desired_count    = var.app_count
      subnets          = module.vpc.private_subnets
      security_groups  = [aws_security_group.ecs_task.id]

      # Load balancer
      load_balancer = {
        target_group_arn = module.alb.target_groups[0].arn
        container_name   = "${var.project_name}-service"
        container_port   = var.container_port
      }
    }
  }

  tags = {
    Project = var.project_name
  }
}

resource "aws_security_group" "ecs_task" {
  name        = "${var.project_name}-ecs-task-sg"
  description = "Security group for the ECS task"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port       = var.container_port
    to_port         = var.container_port
    protocol        = "tcp"
    security_groups = [aws_security_group.lb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

#
# CloudFront
#
module "cloudfront" {
  source  = "terraform-aws-modules/cloudfront/aws"
  version = "~> 4.0"

  aliases = ["${var.project_name}.example.com"]

  comment             = "CloudFront for ${var.project_name}"
  enabled             = true
  is_ipv6_enabled     = true
  price_class         = "PriceClass_100"
  retain_on_delete    = false
  wait_for_deployment = false

  origin = {
    "alb" = {
      domain_name = module.alb.lb_dns_name
      custom_origin_config = {
        http_port              = 80
        https_port             = 443
        origin_protocol_policy = "http-only"
        origin_ssl_protocols   = ["TLSv1.2"]
      }
    }
  }

  default_cache_behavior = {
    target_origin_id           = "alb"
    viewer_protocol_policy     = "redirect-to-https"
    allowed_methods            = ["GET", "HEAD", "OPTIONS"]
    cached_methods             = ["GET", "HEAD", "OPTIONS"]
    compress                   = true
    cache_policy_id            = "658327ea-f89d-4fab-a63d-7e88639e58f6" # CachingOptimized
    response_headers_policy_id = "67f7725c-6f97-4210-82d7-5512b31e9d03" # CORS-with-preflight
  }

  # This is a placeholder for a real certificate
  viewer_certificate = {
    cloudfront_default_certificate = true
  }

  tags = {
    Project = var.project_name
  }
}
