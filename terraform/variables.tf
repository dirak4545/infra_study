variable "aws_region" {
  description = "리소스를 만들 AWS 리전"
  type        = string
  default     = "ap-southeast-2"
}

variable "project" {
  description = "리소스 이름과 태그에 쓰는 프로젝트 이름"
  type        = string
  default     = "kolas-rag"
}

variable "environment" {
  description = "환경 이름. Parameter Store 경로 /kolas-rag/prod/ 와 맞춘다."
  type        = string
  default     = "prod"
}
