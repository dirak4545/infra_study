# 지금은 backend 블록이 없다. state는 이 폴더의 terraform.tfstate에 저장된다.
# 이 파일은 이 컴퓨터에만 있고 .gitignore로 커밋에서 빠져 있다.
#
# 나중에 S3로 옮길 때 아래 주석을 풀고, 버킷을 만든 뒤
# terraform init -migrate-state 를 실행한다.
#
terraform {
  backend "s3" {
    bucket       = "kolas-rag-tfstate-d7e409512ea24514d508e43c11"
    key          = "prod/terraform.tfstate"
    region       = "ap-southeast-2"
    encrypt      = true
    use_lockfile = true
  }
}
