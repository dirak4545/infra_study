resource "aws_s3_bucket" "practice" {
  bucket_prefix = "kolas-rag-practice-"

  tags = {
    Project = "kolas-rag"
  }
}

resource "aws_s3_bucket_versioning" "practice" {
  bucket = aws_s3_bucket.practice.id

  versioning_configuration {
    status = "Enabled"
  }
}
