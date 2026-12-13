variable "name_prefix" {
  description = "리소스 이름 접두어 (예: kolas-rag-prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS 리전 (S3 Endpoint 서비스 이름에 사용)"
  type        = string
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_a" {
  description = "첫번째 가용 영역"
  type        = string
  default     = "ap-southeast-2a"
}

variable "az_c" {
  description = "두번째 가용 영역"
  type        = string
  default     = "ap-southeast-2c"
}

