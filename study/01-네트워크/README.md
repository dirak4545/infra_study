# 1. 네트워크

상태: 진행 중. 개념을 읽은 뒤 [손코딩: 네트워크와 원격 state](01-손코딩.md)를 따라 한다.

코드가 들어갈 곳: [`terraform/modules/network`](../../terraform/modules/network/main.tf)

그림에서의 자리: [아키텍처 한 장](../reference/아키텍처-한장.md)의 서브넷 표.

## 같은 EC2에서 요청 세 개를 보내면

KOLAS 문서 한 건을 처리하는 백엔드를 떠올려 보자. EC2에서 S3의 원문을 읽고, 외부 API를 호출해 임베딩을 만든 다음, 결과를 RDS에 저장한다. 세 요청 모두 같은 서버에서 출발한다. **목적지 IP가 다르면 지나가는 경로도 달라진다.**

```text
EC2 (10.0.11.20)
  ├─ 원문 읽기    → S3 Gateway Endpoint → 같은 리전의 S3
  ├─ 임베딩 요청  → NAT Gateway → Internet Gateway → 인터넷 → 외부 API
  └─ 결과 저장    → VPC 내부 경로(local) → RDS (10.0.12.30)
```

주소는 이해를 위한 예시다. 아래에서는 이 경로를 어떻게 정하는지 IPv4 기준으로 살펴본다.

## 1. 서브넷은 서버가 주소를 받는 구역이다

외부 사용자의 요청은 로드 밸런서(ALB)가 받고, 애플리케이션과 DB는 내부에서만 연결을 받게 하고 싶다. 그러려면 각 자원을 어디에 놓고 어떤 경로를 쓸지 정해야 한다.

**VPC**는 AWS에서 우리가 쓰는 가상 네트워크다. **서브넷(Subnet)**은 그 안에서 나눠 쓰는 IP 주소 범위다. 서브넷 하나는 가용 영역(AZ) 한 곳에 속한다. 이 설계에서는 두 가용 영역에 퍼블릭과 프라이빗을 한 쌍씩 둔다.

| 가용 영역 | 퍼블릭 서브넷 | 프라이빗 서브넷 |
|---|---|---|
| a | `public-a` · `10.0.1.0/24` | `private-a` · `10.0.11.0/24` |
| c | `public-c` · `10.0.2.0/24` | `private-c` · `10.0.12.0/24` |

VPC의 `10.0.0.0/16`은 앞 두 숫자 `10.0`이 고정된 범위다. 그중 `private-a`의 `10.0.11.0/24`는 앞 세 숫자 `10.0.11`이 고정된다. 예시 EC2의 IP `10.0.11.20`이 여기에 속한다. `/16`과 `/24`는 앞에서부터 고정할 비트 수를 뜻한다.

## 2. 라우트 테이블은 목적지별로 다음 경로를 정한다

백엔드 라우터가 `/health` 같은 URL 경로를 보고 핸들러를 고른다면, **라우트 테이블(Route Table)**은 목적지 IP를 보고 다음에 어디로 보낼지 고른다. 서브넷 하나에는 라우트 테이블 하나가 적용되고, 여러 서브넷이 같은 표를 쓸 수 있다.

이 프로젝트에서는 `public-a`와 `public-c`가 퍼블릭 표를, `private-a`와 `private-c`가 프라이빗 표를 공유한다. 두 표를 나란히 읽어 보자.

| 목적지 IP 범위 | 퍼블릭 표의 다음 경로 | 프라이빗 표의 다음 경로 |
|---|---|---|
| `10.0.0.0/16` | `local` (VPC 내부) | `local` (VPC 내부) |
| 같은 리전의 S3 주소 목록 | 기본 경로 사용 | S3 Gateway Endpoint |
| `0.0.0.0/0` (기본 경로) | Internet Gateway | NAT Gateway |

**여러 줄에 맞으면 가장 구체적인 범위가 우선한다.** `0.0.0.0/0`은 모든 IPv4 주소에 맞아서 더 구체적인 경로가 없을 때 쓰인다.

예를 들어 EC2가 RDS의 `10.0.12.30`으로 보낼 때는 `10.0.0.0/16`과 `0.0.0.0/0`이 모두 맞는다. `/16`이 더 구체적이므로 `local`을 쓴다. EC2와 RDS가 서로 다른 서브넷에 있어도 VPC 안에서 통신한다.

## 3. 인터넷에 나갈 때 왜 게이트웨이가 두 개일까?

**인터넷**은 외부 API를 비롯한 전 세계의 네트워크가 서로 연결된 망이다. **Internet Gateway(IGW)**는 우리 VPC와 인터넷을 연결하는 AWS 구성 요소다. 서브넷의 라우트 테이블에 IGW로 직접 가는 경로가 있으면 퍼블릭, 없으면 프라이빗이다.

프라이빗 EC2의 `10.0.11.20`은 사설 IP다. 외부 API 서버는 인터넷을 통해 이 주소로 직접 응답을 보낼 수 없다. **NAT(Network Address Translation)**는 이렇게 사설 IP를 쓰는 서버가 외부와 통신할 수 있도록 IP 주소를 바꾸는 기술이다. 이 설계에서는 `public-a`에 퍼블릭 NAT Gateway 하나를 둔다.

1. **EC2가 요청한다.** 외부 API 주소는 VPC와 S3 범위에 속하지 않는다. 프라이빗 표의 기본 경로를 따라 NAT Gateway로 간다.
2. **NAT Gateway가 출발지 주소를 바꾼다.** EC2의 사설 IP를 NAT Gateway의 사설 IP로 바꾸고 어떤 연결인지 기록한다.
3. **인터넷으로 나간다.** NAT Gateway가 있는 `public-a`의 기본 경로는 IGW다. IGW가 NAT Gateway의 사설 IP를 연결된 공인 IP(Elastic IP)로 바꾼다. 외부 API에는 이 공인 IP가 보인다.
4. **응답이 돌아온다.** IGW와 NAT Gateway가 변환을 거꾸로 적용한다. NAT Gateway는 기록해 둔 연결을 찾아 응답을 원래 EC2에 돌려준다.

집에서 노트북으로 웹사이트를 열 때도 집 공유기가 비슷한 일을 한다. 노트북이 먼저 시작한 요청의 응답은 돌아온다. 반면 인터넷 사용자가 NAT Gateway의 공인 IP로 새 연결을 시작해 우리 EC2에 직접 접속할 수는 없다.

### 그럼 사용자가 우리 서버의 `/health`를 호출할 때는?

```text
인터넷 사용자 → IGW → 퍼블릭 ALB → VPC 내부 경로(local) → 프라이빗 EC2:8000
```

ALB가 사용자 연결을 받고 EC2의 사설 IP로 요청을 전달한다. EC2는 ALB에 응답하고, ALB가 사용자에게 응답한다. 이 과정에서 NAT Gateway를 거칠 필요가 없다. 퍼블릭 서브넷에서도 실제 인터넷 연결에는 공인 IP와 보안 그룹의 허용 규칙이 필요하다.

## 4. S3에 갈 때는 왜 NAT를 건너뛸까?

S3에서 문서를 많이 읽으면 NAT Gateway를 통과하는 데이터에도 처리 비용이 든다. **S3 Gateway Endpoint**는 같은 리전의 S3로 가는 트래픽을 AWS 내부망으로 보내는 경로를 제공한다.

프라이빗 라우트 테이블에 이 엔드포인트를 연결하면 AWS가 관리하는 S3 IP 주소 목록(`prefix list`)을 목적지로 하는 경로가 자동으로 추가된다. 이 목록에 포함된 주소는 `0.0.0.0/0`보다 구체적으로 일치한다. 그래서 애플리케이션은 같은 S3 호출 코드를 쓰면서도 NAT와 IGW를 건너뛴다. 파일을 읽을 권한은 IAM과 버킷 정책에서 별도로 결정한다.

### 경로를 직접 골라 보기

프라이빗 표에서 `0.0.0.0/0 → NAT Gateway` 한 줄만 가렸다고 생각해 보자. 위의 세 요청 중 어느 것이 실패할까?

**정답**은 외부 임베딩 API 호출이다. RDS에는 `local` 경로가 있고, 같은 리전의 S3에는 엔드포인트 경로가 남아 있다. 세 요청 중 외부 API만 기본 경로에 의존한다.

## AWS 공식 문서

- [서브넷의 종류](https://docs.aws.amazon.com/ko_kr/vpc/latest/userguide/configure-subnets.html) · [라우트 테이블과 경로 선택](https://docs.aws.amazon.com/ko_kr/vpc/latest/userguide/subnet-route-tables.html)
- [Internet Gateway](https://docs.aws.amazon.com/ko_kr/vpc/latest/userguide/VPC_Internet_Gateway.html) · [NAT Gateway의 주소 변환](https://docs.aws.amazon.com/ko_kr/vpc/latest/userguide/vpc-nat-gateway.html) · [S3 Gateway Endpoint](https://docs.aws.amazon.com/ko_kr/vpc/latest/privatelink/gateway-endpoints.html)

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
