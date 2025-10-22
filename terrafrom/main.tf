terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-south-1"
   profile = "learning"
}

module "ecr" {
  source = "./ECR-Module"
}

module "alb" {
  source = "./Alb"
}
module "ECS"{
  source = "./ECS-Module"
    alb_sg_id = module.alb.alb_sg_id 
  frontend_tg_arn = module.alb.frontend_tg_arn
  #backend_tg_arn  = module.alb.backend_tg_arn
  http_listener_arn   = module.alb.http_listener_arn

}

