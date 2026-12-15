output "s3_bucket_name" {
  value = aws_s3_bucket.main.bucket
}

output "s3_bucket_arn" {
  value = aws_s3_bucket.main.arn
}

output "aws_ecr_repository_url" {
  value = aws_ecr_repository.was.repository_url
}

output "log_group_name" {
  value = aws_cloudwatch_log_group.was.name
}


output "db_endpoint" {
  value = aws_db_instance.main.address
}

output "db_secret_arn" {
  description = "RDS가 관리하는 시크릿(rds!db-...)의 ARN. 4단계에서 IAM 정책에 쓴다."
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}
