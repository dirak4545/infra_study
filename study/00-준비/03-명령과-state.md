# 명령과 state

[준비 단계로 돌아가기](README.md)

명령은 `terraform/`에서 실행한다. 저장소 루트에서 실행하면 `.tf` 파일을 찾지 못한다.

```bash
cd /Volumes/ssd/infra/terraform
```

## 왜 명령이 네 단계인가

파일을 저장했다고 AWS가 바뀌는 것이 아니다. Terraform은 파일을 읽고, 차이를 계산하고, 그다음에야 API를 호출한다. 계산과 호출을 일부러 나눠 두었다. 호출 전에 무엇을 만들지 눈으로 확인하기 위해서다.

## 네 명령

### `terraform init`

provider 실행 파일을 받고, `main.tf`가 가리키는 모듈 폴더를 연결한다. AWS API를 호출하지 않는다. 이 저장소에서는 이미 한 번 성공했다. 모듈을 추가하거나 backend를 바꾸면 다시 실행한다.

`init`이 만든 `.terraform/` 폴더는 provider 바이너리다. 용량이 크고 다시 받을 수 있으므로 커밋하지 않는다.

### `terraform plan`

코드가 말하는 결과와 지금 AWS의 차이를 목록으로 보여 준다. `+`는 생성, `~`는 수정, `-`는 삭제다. AWS는 바꾸지 않는다.

provider가 접속을 확인하므로 AWS 자격 증명이 필요하다. 이 저장소에서는 아직 `plan`을 실행하지 않았다. 리소스가 없으므로, 자격 증명이 있는 상태에서 실행하면 생성할 AWS 리소스 없이 output만 계산되는 것이 기대되는 결과다. 이 문장을 확인한 사실은 아니다.

### `terraform apply`

직전 `plan`과 같은 계산을 다시 하고, 승인하면 그 차이대로 AWS를 바꾼다. 승인은 프롬프트에 `yes`를 입력하는 것이다. 이 프로젝트에서는 대상과 영향을 확인한 뒤에만 실행한다.

만든 것이 마음에 들지 않으면 코드를 고치고 다시 `plan`한다. 콘솔에서 같이 고치면 파일과 AWS가 어긋난다. 콘솔에서 확인한 변경은 [기록](../기록/README.md)에 남기고, 유지할 값은 코드로 다시 적는다.

### `terraform destroy`

이 설정이 state에 기록해 둔 리소스만 지운다. 콘솔에서 따로 만든 리소스는 이 명령의 대상이 아니다. 공부를 마치면 `destroy`로 요금이 계속 나가는 리소스를 지운다. 실행은 승인 뒤다.

## state

`apply`가 성공하면 `terraform.tfstate`가 생긴다. 이 파일은 코드의 주소와 AWS가 부여한 실제 ID를 짝지어 둔 장부다.

예를 들어 코드의 `aws_vpc.main`이 AWS의 `vpc-0abc...`라는 식이다. 다음 `plan`은 이 장부가 있어야 "새로 만들 것"과 "이미 만든 것"을 가른다. 장부가 없는데 코드만 있으면 Terraform은 그 VPC를 아직 없는 것으로 보고 하나 더 만들려 한다.

그래서 state는 다음 규칙을 따른다.

- 손으로 고치지 않는다. ID 관계가 깨진다.
- 커밋하지 않는다. 리소스 ID와 함께 비밀번호가 들어갈 수 있다. `.gitignore`가 `*.tfstate`를 제외한다.
- 복사본을 두 벌 두지 않는다. 한 장부만 진실이다.

지금은 backend 블록이 없어서 장부가 `terraform/` 폴더 안에만 있다. 이 컴퓨터에서만 공부하는 동안은 이것으로 충분하다.

다른 컴퓨터에서도 같은 장부를 보려면 S3에 둔다. `backend.tf`에 그 형태가 주석으로 있다. 버킷이 생기기 전에 주석을 풀면 `init`이 실패한다. 네트워크 단계에서 장부를 옮길 때 `terraform init -migrate-state`로 로컬 파일을 S3로 옮긴다.

여럿이 동시에 `apply`하면 장부가 엇갈린다. S3 backend의 `use_lockfile = true`는 그 겹침을 막는 잠금이다. 지금은 혼자 쓰고 로컬 장부라서 잠금이 없다. `apply`는 한 번에 하나만 실행한다.

## 같이 쓰는 명령

| 명령 | 하는 일 | AWS를 바꾸는가 |
|---|---|---|
| `terraform fmt -recursive` | 들여쓰기를 Terraform 형식으로 맞춘다 | 아니오 |
| `terraform validate` | 문법과 참조가 맞는지 본다. 자격 증명이 없어도 된다 | 아니오 |
| `terraform output` | `apply` 이후 output 값을 출력한다 | 아니오 |
| `terraform plan` | 차이를 보여 준다 | 아니오 |
| `terraform apply` | 차이를 AWS에 반영한다 | 예 |
| `terraform destroy` | state에 있는 리소스를 지운다 | 예 |

`fmt`와 `validate`는 이 뼈대를 만들 때 이미 통과했다.

## 확인

1. `plan`과 `apply` 중 AWS API로 리소스를 만드는 쪽은 어느 것인가.
2. state 파일이 없을 때 같은 코드를 다시 `apply`하면 Terraform은 기존 VPC를 어떻게 보는가.
3. `.terraform.lock.hcl`은 커밋하고 `terraform.tfstate`는 커밋하지 않는 이유는 각각 무엇인가.
