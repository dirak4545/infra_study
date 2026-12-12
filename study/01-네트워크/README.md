# 1. 네트워크

상태: 아직 시작 전. [0. 준비](../00-준비/README.md)의 확인 질문을 말한 뒤에 시작한다.

코드가 들어갈 곳: [`terraform/modules/network`](../../terraform/modules/network/main.tf)

그림에서의 자리: [아키텍처 한 장](../reference/아키텍처-한장.md)의 서브넷 표.

## 왜 서버보다 먼저인가

EC2와 RDS는 서브넷 안에 놓인다. 서브넷이 어느 가용 영역에 있고, 기본 경로가 인터넷인지 NAT인지를 정해야 그 위에 서버를 올릴 수 있다. 인터넷에서 직접 보이는 문을 여기서 정한다. 이 프로젝트에서 그 문은 ALB가 놓일 퍼블릭 서브넷뿐이다.

## 만들 것

- VPC `10.0.0.0/16`
- 서브넷 4개: public-a, public-c, private-a, private-c
- 인터넷 게이트웨이
- NAT Gateway 1개 (public-a)
- 퍼블릭 라우트 테이블, 프라이빗 라우트 테이블
- S3 Gateway Endpoint

## 이 단계에서 만나는 Terraform

- `resource`로 AWS 객체를 선언한다
- 한 리소스의 ID를 다른 리소스의 인자로 넘긴다
- `variable`과 `output`으로 모듈 밖과 값을 주고받는다
- 로컬 state를 S3 backend로 옮긴다

## 같이 보는 CS

IP, CIDR, 라우팅, NAT. `10.0.0.0/16`이 왜 서브넷 네 개를 담을 수 있는지는 이 단계에서 계산해 본다.

## 완료 기준

퍼블릭 서브넷과 프라이빗 서브넷의 차이를 말한다. 차이는 "어느 라우트 테이블의 `0.0.0.0/0`이 어디로 가는가"로 설명한다.
