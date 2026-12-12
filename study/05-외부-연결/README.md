# 5. 외부 연결

상태: 아직 시작 전.

코드가 들어갈 곳: [`terraform/modules/edge`](../../terraform/modules/edge/main.tf)

도메인은 아직 없다. 도메인이 생기기 전에는 HTTP로 먼저 확인하고, 도메인이 정해지면 이 단계의 HTTPS까지 닫는다.

## 왜 ALB가 인증서를 가지는가

인증서를 EC2 안에 두면 서버가 늘 때마다 인증서를 복사해야 한다. ALB가 HTTPS를 끝내고(TLS 종료) EC2로는 HTTP를 넘기면, 인증서는 ALB의 리스너 한 곳에만 있으면 된다. EC2 보안 그룹은 ALB에게만 8000을 연다.

## 만들 것

- ALB. 퍼블릭 서브넷 두 개, ALB-SG
- 443 리스너. ACM 인증서, 대상은 Target Group
- 80 리스너. 443으로 리다이렉트
- Route 53 A 레코드. 별칭으로 ALB를 가리킨다
- 도메인 이름은 Parameter Store의 값을 쓴다. 코드에 도메인을 직접 적지 않는다

## 이 단계에서 만나는 Terraform

모듈 사이를 값으로 연결한다. Target Group의 ARN, 서브넷 ID, 보안 그룹 ID가 `compute`와 `network`와 `security`에서 output으로 나와 `edge`의 입력이 된다.

## 같이 보는 CS

DNS, HTTP, TLS. 브라우저가 도메인으로 접속할 때 이름이 어디로 풀리고, 암호화는 어느 구간에서 끝나는지 말한다.

## 완료 기준

도메인이 있으면 `curl https://<도메인>/health`가 200이다. 도메인이 없으면 HTTP로 같은 경로가 200인 것까지를 이 단계의 중간 기준으로 둔다.
