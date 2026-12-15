# S3, ECR, RDS, Parameter Store, Secrets Manager
data "aws_caller_identity" "current" {}

locals {
  bucket_name  = "${var.name_prefix}-${data.aws_caller_identity.current.account_id}"
  param_prefix = "/kolas-rag/prod"
  log_group    = "/kolas-rag/was"
}

resource "aws_s3_bucket" "main" {
  bucket        = local.bucket_name
  force_destroy = true #학습용: 파일이 들어 있어도 destroy 된다. 실제 운영에서는 false로 한다.

  tags = {
    Name = local.bucket_name
  }
}

resource "aws_s3_bucket_public_access_block" "main" {
  bucket = aws_s3_bucket.main.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "main" {
  bucket = aws_s3_bucket.main.id

  versioning_configuration {
    status = "Enabled" # Disabled = versioning off, Enabled = versioning on
  }
}

resource "aws_ecr_repository" "was" {
  name                 = "kolas-rag-was"
  image_tag_mutability = "IMMUTABLE" #한 번 쓴 태그를 덮어쓸 수 없다.
  force_delete         = true        #학습용: 이미지가 들어 있어도 destroy 된다. 실제 운영에서는 false로 한다.

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_lifecycle_policy" "was" {
  repository = aws_ecr_repository.was.name

  policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "최근 이미지 10개만 유지"
        selection = {
          tagStatus   = "any"
          countType   = "imageCountMoreThan"
          countNumber = 10
        }
        action = {
          type = "expire"
        }
      }
    ]
  })
}

resource "aws_ssm_parameter" "app_port" {
  name  = "${local.param_prefix}/APP_PORT"
  type  = "String"
  value = tostring(var.app_port)
}

resource "aws_ssm_parameter" "s3_bucket" {
  name  = "${local.param_prefix}/S3_BUCKET"
  type  = "String"
  value = aws_s3_bucket.main.bucket
}

resource "aws_ssm_parameter" "domain" {
  name  = "${local.param_prefix}/DOMAIN"
  type  = "String"
  value = "example.invalid" # 도메인이 없으니 임시 값. 5단계에서 실제 값으로 바꾼다.

  lifecycle {
    ignore_changes = [value] # 나중에 콘솔이나 CLI로 바꾼 값을 Terraform이 되돌리지 않게 한다
  }
}

resource "aws_cloudwatch_log_group" "was" {
  name              = local.log_group
  retention_in_days = 14 # 보관 기간을 정하지 않으면 영구 보관이라 비용이 계속 쌓인다
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.name_prefix}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name = "${var.name_prefix}-db-subnet-group"
  }
}

resource "aws_db_instance" "main" {
  identifier = "${var.name_prefix}-db"

  engine         = "postgres"
  engine_version = var.db_engine_version
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "kolas"
  username = "kolas_admin"

  manage_master_user_password = true

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false

  multi_az = false

  #학습용 설정: 지울 때 막히지 않게 한다. 운영에서는 아래 세 줄을 반대로 둔다.
  skip_final_snapshot     = true
  deletion_protection     = false
  backup_retention_period = 1

  tags = {
    Name = "${var.name_prefix}-db"
  }
}
