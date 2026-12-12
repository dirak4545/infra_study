# 6. 배포 자동화

상태: 아직 시작 전.

인프라 모듈과 별도로, 애플리케이션 저장소에 GitHub Actions 워크플로가 생긴다. AWS 쪽 역할은 [`terraform/modules/security`](../../terraform/modules/security/main.tf)의 IAM에 둔다.

## 왜 액세스 키를 GitHub에 넣지 않는가

GitHub Actions가 장기 액세스 키를 가지면, 그 키가 로그나 저장소 설정에 남는 순간 AWS 권한이 유출된다. OIDC는 이번 실행에만 짧은 자격 증명을 빌려 준다. 신뢰 정책은 이 저장소의 `main` 브랜치만 그 역할을 맡도록 좁힌다.

## 만들 것

- IAM의 GitHub OIDC 공급자
- 배포 역할. ECR에 이미지를 넣고 `ssm:SendCommand`만
- GitHub 변수 `AWS_DEPLOY_ROLE_ARN`
- `deploy.yml`

흐름은 이렇다.

```
main에 push
  → OIDC로 AWS 역할을 맡음
  → 이미지를 커밋 SHA 태그로 ECR에 push
  → SHA를 Parameter Store에 기록
  → SSM으로 EC2의 배포 스크립트 실행
  → /health 확인
```

SHA 태그는 4단계의 user data와 같은 값을 본다. 새 인스턴스가 뜨면 Parameter Store의 SHA를 받고, 이미 떠 있는 인스턴스는 SSM 명령으로 그 SHA를 받는다.

## 같이 보는 CS

인증 토큰. 장기 비밀과, 이번 요청에만 유효한 토큰의 차이를 말한다.

## 완료 기준

더미 응답을 조금 바꿔 `main`에 push하면, 도메인(또는 ALB)의 `/health` 응답이 그 변경으로 바뀐다.
