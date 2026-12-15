# 3. 저장소와 데이터베이스

상태: 손코딩 가이드 준비됨. [손코딩: 저장소와 DB](01-손코딩.md)를 따라 한다.

코드가 들어갈 곳: [`terraform/modules/data`](../../terraform/modules/data/main.tf)

## 왜 서버보다 먼저인가

EC2가 기동할 때 ECR에서 이미지를 받고, S3와 Parameter Store와 DB 비밀번호를 읽는다. 읽을 대상이 먼저 있어야 서버의 첫 부팅 스크립트를 적을 수 있다.

벡터 검색은 별도 제품 없이 RDS PostgreSQL의 pgvector로 한다. 문서 메타데이터와 임베딩을 한 테이블에 두고 SQL 한 번으로 거르기 위해서다.

## 만들 것

- S3 버킷. 퍼블릭 액세스 차단, 버전 관리
- ECR 리포지토리 `kolas-rag-was`. 이미지 최근 10개만 유지
- Parameter Store `/kolas-rag/prod/...`
- CloudWatch 로그 그룹 `/kolas-rag/was`
- RDS PostgreSQL 16 이상, `db.t4g.micro`, 퍼블릭 액세스 없음, 비밀번호는 Secrets Manager

RDS 시크릿 이름은 `rds!db-...` 형태다. IAM에 그 ARN을 적는 일은 컴퓨트 단계의 역할과 맞춰 본다. 기본 교체 주기는 7일이다.

## 이 단계에서 만나는 Terraform

- `data`로 이미 있는 AWS 값을 읽는다
- `locals`로 이름과 ARN을 한 번에 만든다
- 비밀번호가 state와 로그에 남지 않게 다루는 방법

## 같이 보는 CS

데이터베이스 인덱스. pgvector의 HNSW는 벡터용 인덱스다. 왜 인덱스가 없으면 행이 늘수록 검색이 느려지는지를 말한다.

## 완료 기준

RDS가 퍼블릭 액세스 없이 프라이빗 서브넷에 만들어졌다고 설명한다. 접속 경로는 EC2-SG에서 RDS-SG의 5432뿐이다.
