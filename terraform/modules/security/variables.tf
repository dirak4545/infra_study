variable "name_prefix" {
  description = "리소스 이름 접두어 (예: kolas-rag-prod)"
  type        = string
}

variable "vpc_id" {
  description = "보안 그룹이 속할 VPC ID (network 모듈에게 전달)"
  type        = string
}

variable "app_port" {
  description = "EC2 컨테이너 애플리케이션 포트"
  type        = number
  default     = 8000
}

variable "rds_port" {
  description = "RDS(PostgreSQL) 포트"
  type        = number
  default     = 5432
}
