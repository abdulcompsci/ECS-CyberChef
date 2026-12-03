module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
  environment  = var.environment
}


module "ecr" {
  source       = "./modules/ecr"
  project_name = var.project_name
  environment  = var.environment
}

module "iam" {
  source         = "./modules/iam"
  project_name   = var.project_name
  environment    = var.environment
  oidc-subject   = var.oidc-subject
  repo-cyberchef = module.ecr.repo-cyberchef
}

module "alb" {
  source          = "./modules/alb"
  pubsubnet-az1   = module.vpc.pubsubnet-az1
  pubsubnet-az2   = module.vpc.pubsubnet-az2
  vpc-id          = module.vpc.vpc-id
  project_name    = var.project_name
  environment     = var.environment
  certificate_arn = module.acm.certificate_arn
}


module "ecs" {
  source            = "./modules/ecs"
  image-url         = "${module.ecr.image-url}:${module.ecr.image-tag}"
  vpc-id            = module.vpc.vpc-id
  privsubnet-az1    = module.vpc.privsubnet-az1
  privsubnet-az2    = module.vpc.privsubnet-az2
  repo-cyberchef     = module.ecr.repo-cyberchef
  task-execute-role = module.iam.task-execute-role
  task-role         = module.iam.task-role
  tg-arn            = module.alb.tg-arn
  alb-sg            = module.alb.alb-sg
  project_name      = var.project_name
  environment       = var.environment
}

module "route53" {
  source       = "./modules/route53"
  project_name = var.project_name
  environment  = var.environment
  alb_dns_name = module.alb.alb_dns_name
  zone_id      = module.alb.zone_id
}

module "acm" {
  source       = "./modules/acm"
  project_name = var.project_name
  name         = module.route53.name
  environment  = var.environment
  zone_id      = module.route53.zone_id
}
