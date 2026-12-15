output "name_prefix" {
  description = "앞으로 리소스 이름에 붙일 접두어"
  value       = local.name_prefix
}

output "vpc_id" {
  description = "생성된 VPC ID"
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "퍼블릭 서브넷 ID 목록"
  value       = module.network.public_subnet_ids
}

output "private_subnet_ids" {
  description = "프라이빗 서브넷 ID 목록"
  value       = module.network.private_subnet_ids
}

output "alb_sg_id" {
  description = "ALB 보안 그룹 ID 목록"
  value       = module.security.alb-sg-id
}

output "ec2_sg_id" {
  description = "EC2 보안 그룹 ID 목록"
  value       = module.security.ec2-sg-id
}

output "rds_sg_id" {
  description = "RDS 보안 그룹 ID 목록"
  value       = module.security.rds-sg-id
}

output "db_endpoint" {
  value = module.data.db_endpoint
}

output "ecr_repository_url" {
  value = module.data.aws_ecr_repository_url
}
