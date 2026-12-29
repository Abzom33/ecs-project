module "vpc" {
  source            = "./modules/vpc"
  cidr_ipv4         = var.cidr_ipv4
  availability_zone = var.availability_zone
}


data "aws_ecr_repository" "app" {
  name = var.ecr-repo
}


removed {
  from = module.ecr.aws_ecr_repository.app

  lifecycle {
    destroy = false
  }
}

module "ecs" {
  source                = "./modules/ecs"
  ecs-cluster           = var.ecs-cluster
  ecs-service           = var.ecs-service
  image                 = "${data.aws_ecr_repository.app.repository_url}:${var.image_tag}"
  ecs-task_definition   = var.ecs-task_definition
  target_group_arn      = module.alb.target_group_arn
  private_subnet_ids    = module.vpc.private_subnet_ids
  ecs_security_group_id = module.vpc.ecs_security_group_id
  
}

module "alb" {
  source            = "./modules/alb"
  lb_name           = var.lb_name
  vpc_id            = module.vpc.vpc_id
  security_group_id = module.vpc.security_group_id
  public_subnet_ids = module.vpc.public_subnet_ids
  certificate_arn   = module.acm.certificate_arn
}

module "acm" {
  source      = "./modules/acm"
  domain_name = var.domain_name
  lb_dns_name = module.alb.lb_dns_name
  lb_zone_id  = module.alb.zone_id
}

