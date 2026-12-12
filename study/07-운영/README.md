# 7. 운영

상태: 아직 시작 전.

알람이 참조할 ALB, Target Group, RDS는 5단계까지 만들어져 있어야 한다.

## 왜 마지막인가

알람은 감시할 대상의 이름이 있어야 만들 수 있다. 대상이 없는 알람은 배울 내용이 적다. 인프라가 한 번 도통한 뒤에, 죽은 서버와 5XX와 디스크를 어떻게 알아채는지를 붙인다.

## 만들 것

- SNS 토픽과 이메일 구독
- CloudWatch 알람 세 개
  - Target Group `UnHealthyHostCount`가 1 이상
  - ALB `HTTPCode_Target_5XX_Count` 급증
  - RDS `FreeStorageSpace` 부족
- 콘솔에서 만든 리소스가 있으면 `terraform import`로 state에 들여오는 연습

로그 그룹 `/kolas-rag/was`의 보존 기간은 3단계에서 14일에서 30일 사이로 정해 둔다. 기간이 없으면 로그 요금이 계속 쌓인다.

## 같이 보는 CS

장애를 알아채는 지점과, 알아챈 뒤 누가 교체하는가. 헬스 체크에 실패한 인스턴스는 ALB가 빼 내고, Auto Scaling Group이 Launch Template으로 다시 만든다.

## 완료 기준

EC2 한 대를 종료했을 때 Auto Scaling Group이 새 인스턴스를 띄우고, `/health`가 다시 200이 되는 것을 확인한다.
