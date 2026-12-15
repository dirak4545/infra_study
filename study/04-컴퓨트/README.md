# 4. 컴퓨트

상태: 손코딩 가이드 준비됨. [손코딩: 컴퓨트](01-손코딩.md)를 따라 한다. 더미 앱은 [`dummy-app/`](../../dummy-app)에 있다.

코드가 들어갈 곳: [`terraform/modules/compute`](../../terraform/modules/compute/main.tf)

## 왜 이 구성인가

서버를 한 대만 콘솔에서 만들면, 그 인스턴스가 죽었을 때 같은 설정을 다시 누르는 일이 된다. Launch Template에 "이렇게 만들어라"를 적어 두고 Auto Scaling Group이 그 설계도로 최소 1대, 최대 2대를 유지하게 한다.

서버는 프라이빗 서브넷에 둔다. 밖에서는 ALB만 보고, 운영자는 SSM으로 들어간다. 키 페어와 22번 포트는 만들지 않는다.

WAS 코드가 아직 없으므로 `/health`에 200을 주는 더미 이미지를 ECR에 올려 기동을 확인한다.

## 만들 것

- EC2가 쓸 IAM 역할. SSM, ECR 읽기, CloudWatch, 필요한 S3·파라미터·시크릿만
- 더미 컨테이너와 배포 스크립트
- Launch Template. Amazon Linux 2023, `t3.small`, 키 페어 없음
- Target Group. 포트 8000, 헬스 체크 `/health`
- Auto Scaling Group. 최소 1, 원함 1, 최대 2

배포에 쓸 이미지 태그는 `latest`만 믿지 않는다. 배포하는 SHA를 Parameter Store에 두고, 새 EC2의 user data가 그 값을 읽게 한다. `latest`만 쓰면 롤백 뒤에 새로 뜨는 서버가 문제 버전을 다시 받는다.

## 이 단계에서 만나는 도구

- `templatefile`과 user data
- Docker, Bash
- IAM 최소 권한

## 같이 보는 CS

프로세스, 포트, 리눅스 권한, 환경 변수. 컨테이너가 8000을 듣고, 보안 그룹도 8000만 ALB에게 연다는 점을 연결해서 말한다.

## 완료 기준

Session Manager로 EC2에 들어가 `/health`를 확인하고, RDS에서 `CREATE EXTENSION vector;`를 실행한다.
