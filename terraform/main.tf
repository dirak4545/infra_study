# 이 폴더가 루트 모듈이다. 같은 폴더의 .tf 파일은 전부 하나의 설정으로 합쳐진다.
# AWS 리소스는 아래 모듈 안에 단계별로 추가한다.

module "network" {
  source = "./modules/network"

  name_prefix = local.name_prefix
  aws_region  = var.aws_region
}

module "security" {
  source = "./modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
}

module "data" {
  source = "./modules/data"

  name_prefix        = local.name_prefix
  private_subnet_ids = module.network.private_subnet_ids
  rds_sg_id          = module.security.rds-sg-id
}

module "compute" {
  source = "./modules/compute"
}

module "edge" {
  source = "./modules/edge"
}
