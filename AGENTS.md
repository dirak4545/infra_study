# KOLAS RAG 인프라 학습 프로젝트

## 프로젝트
- 클라우드 인프라 공부를 위한 프로젝트다. 빨리 완성하는 것보다 사용자가 이해하는 것이 우선이다.
- KOLAS RAG 시스템이 올라갈 AWS 인프라를 Terraform으로 만든다.
- 백엔드와 프론트엔드 코드는 범위 밖이다. `/health`를 돌려주는 더미 컨테이너로 검증한다.
- 설계 문서: `/Volumes/ssd/KOLAS RAG 배포 인프라 아키텍처.md`
- 학습 노트: `study/README.md`. Terraform 코드는 `terraform/`에 둔다.

## 사용자
- 백엔드 개발자다.
- 배포 경험은 EC2, RDS, S3를 기본적으로 써 본 정도다.
- Terraform을 배우면서 CS 기초도 함께 보충하려고 한다.

## 목표 아키텍처
`사용자 → Route 53 → ALB(HTTPS 종료) → EC2(Docker) → RDS(PostgreSQL + pgvector) / S3`

- 리전 `ap-southeast-2`, VPC 1개(`10.0.0.0/16`), AZ 2개
- 퍼블릭 서브넷: ALB, NAT Gateway(1개)
- 프라이빗 서브넷: EC2(Auto Scaling Group, 1~2대), RDS
- 보안 그룹: 인터넷 → ALB(80, 443) → EC2(8000) → RDS(5432)
- 서버 접속은 SSM Session Manager를 쓴다. 22번 포트는 열지 않는다.
- 배포: GitHub Actions → ECR → SSM → EC2

## 학습 목표

### AWS 서비스
| 분야 | 서비스 |
|---|---|
| 네트워크 | VPC, Subnet, Route Table, Internet Gateway, NAT Gateway, S3 Gateway Endpoint |
| 컴퓨트 | EC2, Launch Template, Auto Scaling Group, ALB, Target Group |
| 데이터와 저장 | RDS for PostgreSQL(pgvector), S3, ECR |
| 도메인과 보안 | Route 53, ACM, IAM, Security Group, Secrets Manager, Parameter Store, Session Manager |
| 운영 | CloudWatch(Logs, Alarm), SNS, Budgets |

### Terraform
- HCL: `provider`, `resource`, `data`, `variable`, `output`, `locals`
- 실행 흐름: `init` → `plan` → `apply` → `destroy`
- state 관리와 S3 원격 backend
- module 분리: `network`, `security`, `data`, `compute`, `edge`
- `import`: 콘솔에서 만든 리소스 가져오기

### 함께 익힐 도구
- Docker, Bash(user data, 배포 스크립트), GitHub Actions(OIDC), AWS CLI, SQL(pgvector)

### CS 기초
- 네트워크: IP, CIDR, 라우팅, NAT, DNS, TCP, HTTP, TLS
- 리눅스: 프로세스, 포트, 권한, 환경변수
- 보안: 최소 권한, 인증 토큰
- 데이터베이스: 인덱스

## 진행 방식 (잠정, 사용자 확정 전)
- Terraform 코드는 사용자가 직접 작성한다. 에이전트는 설명, 힌트, 리뷰를 맡고, 요청받을 때만 코드를 대신 작성한다.
- 새 개념은 "왜 필요한지 → 무엇인지 → 코드" 순서로 설명하고, 관련 CS를 함께 짚는다.
- VPC와 ALB는 콘솔에서 먼저 한 번 만들어 보고, 나머지는 바로 Terraform으로 작성한다.
- 도메인은 미정이다. 없으면 HTTP로 먼저 검증한다.

## 학습 순서
- 현재 단계: 4 (컴퓨트)
- 단계별 손코딩 가이드는 `study/<단계>/`에 둔다. 0단계: `study/00-준비/04-손코딩.md`, 1단계: `study/01-네트워크/01-손코딩.md`
- 4단계 손코딩 가이드: `study/04-컴퓨트/01-손코딩.md`
- 아래 순서대로 진행한다. 완료 기준을 확인한 뒤 다음 단계로 넘어간다.
- 단계를 마치면 사용자 확인을 받고 "현재 단계"를 갱신한다.

| 단계 | 만드는 것 | Terraform, 도구 | CS | 완료 기준 |
|---|---|---|---|---|
| 0. 준비 | 예산 알림, 루트 MFA, 작업용 계정, 도구 설치 | `init`, `plan`, `apply`, `destroy`, state | 선언형 방식 | 간단한 리소스 하나를 만들고 지운다 |
| 1. 네트워크 | VPC, 서브넷 4개, Internet Gateway, NAT Gateway, Route Table, S3 Endpoint | `resource`, `variable`, `output`, 리소스 참조, S3 backend | IP, CIDR, 라우팅, NAT | 퍼블릭과 프라이빗 서브넷의 차이를 설명한다 |
| 2. 보안 그룹 | ALB-SG, EC2-SG, RDS-SG | 보안 그룹 간 참조 | 포트, TCP | 각 규칙의 출처가 왜 그것인지 설명한다 |
| 3. 저장소와 DB | S3, ECR, Parameter Store, CloudWatch 로그 그룹, RDS | `data`, `locals`, 비밀값과 state | DB, 인덱스 | RDS가 퍼블릭 액세스 없이 생성된다 |
| 4. 컴퓨트 | IAM 역할, 더미 컨테이너, Launch Template, Target Group, Auto Scaling Group | `templatefile`, user data, Docker, Bash | 최소 권한, 리눅스, 프로세스 | Session Manager로 접속해 `/health`를 확인하고 `CREATE EXTENSION vector`를 실행한다 |
| 5. 외부 연결 | ALB, Route 53, ACM | module 분리 | DNS, HTTP, TLS | `curl https://<도메인>/health`가 200이다 |
| 6. 배포 자동화 | GitHub OIDC, 배포 역할, GitHub Actions | AWS CLI, YAML | 인증 토큰 | push하면 바뀐 응답이 보인다 |
| 7. 운영 | SNS, CloudWatch Alarm | `import` 연습 | 장애 감지와 복구 | EC2를 종료해도 자동으로 다시 뜬다 |

## 설계 문서를 적용할 때 주의할 점
- 배포 태그: 문서대로 `latest`를 쓰면, 롤백해도 새로 뜨는 EC2가 문제 버전을 다시 받는다. 배포할 SHA 태그를 Parameter Store에 저장하고 user data가 읽게 한다.
- DB 시크릿: RDS가 관리하는 시크릿 이름은 `rds!db-...` 형태다. IAM 정책에 해당 시크릿 ARN을 지정한다. 기본 7일마다 교체되는 점도 반영한다.

## 비용
- 최소 구성을 계속 켜 두면 월 약 120달러다(설계 문서 추정).
- 예산 알림을 가장 먼저 만든다.
- 공부를 마칠 때는 `destroy`를 제안한다. 실행은 승인받은 뒤 한다.

## 작업 규칙

### 소통
- 답변과 문서는 한국어로 작성한다. 명령어, 코드, 설정 키는 원문 그대로 쓴다.
- 확인한 사실과 추측을 구분한다. 실행하지 않은 것을 확인했다고 말하지 않는다.

### 작업 방식
- 바꾸기 전에 읽기 전용 명령으로 현재 상태부터 확인한다.
- `plan`, `--dry-run`, `diff`로 변경 내용을 먼저 보여준다.
- 삭제, 재시작, `apply`, `destroy`처럼 실제 환경에 영향을 주는 작업은 대상과 영향을 설명하고 승인받은 뒤 실행한다.
- 위험한 변경에는 되돌리는 방법을 함께 적는다.
- 요청한 범위만 수정한다. 다른 문제를 발견하면 고치지 말고 알려준다.

### 보안
- 키, 토큰, 비밀번호는 파일에 직접 쓰거나 출력하거나 커밋하지 않는다. 예시에는 placeholder를 쓴다.
- `.env`, 인증서, state 파일, 비밀값이 든 `*.tfvars`는 버전 관리에서 제외한다.
- 권한은 필요한 만큼만 준다. 포트를 열거나 접근 범위를 넓히기 전에 알린다.

### 코드와 설정
- 콘솔에서 손으로 한 설정도 기록으로 남긴다.
- Terraform, provider, 이미지, 패키지 버전은 고정한다. `latest`는 쓰지 않는다.
- 스크립트는 여러 번 실행해도 안전하게 작성한다.
