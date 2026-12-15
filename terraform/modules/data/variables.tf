variable "name_prefix" {
  description = "리소스 이름 접두어 (예: kolas-rag-prod)"
  type        = string
}

variable "private_subnet_ids" {
  description = "RDS 서브넷 그룹에 넣을 프라이빗 서브넷 ID 목록"
  type        = list(string)
}

variable "rds_sg_id" {
  description = "RDS에 붙일 붙일 보안 그룹 ID"
  type        = string
}

variable "app_port" {
  description = "Parameter Store에 기록할 앱 포트"
  type        = number
  default     = 8000
}

variable "db_engine_version" {
  description = "PostgresSQL 버전. 정확히 고정한다."
  type        = string
  default     = "16.16"
}
