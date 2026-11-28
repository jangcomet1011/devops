# Week11 - 쿠버네티스 설정과 상태 점검

## 1. ConfigMap

ConfigMap을 사용하여 방명록의 제목과 색상을 변경하였다.

- APP_TITLE: 장혜성의 방명록 (k8s)
- THEME_COLOR: #16a34a → #e11d48

Docker 이미지를 다시 빌드하지 않고 설정값만 변경할 수 있다는 것을 알게 되었다.

## 2. Secret

Secret을 사용하여 Redis 비밀번호를 관리하였다.

Secret에 저장된 값은 Base64 디코딩을 통해 원래 값으로 복원할 수 있다. 따라서 Base64 인코딩은 암호화가 아니며, 실제 비밀번호를 GitHub에 올리지 않도록 주의해야 한다.

## 3. Redis 연결

Redis를 배포하고 방명록에 환경 변수를 전달하였다.

방명록 Pod의 개수를 4개로 증가시키는 실습을 진행하였다.

Redis를 공유 저장소로 사용하면 여러 Pod에서 동일한 데이터를 사용할 수 있다.

## 4. Readiness Probe

- 검사 경로: /readyz
- Redis를 종료하는 장애 실험을 진행하였다.
- Redis를 다시 실행한 후 방명록 Pod 2개가 모두 READY 1/1 상태로 복구되었다.
- 방명록 컨테이너의 재시작 횟수는 0회였다.

Readiness Probe는 요청을 받을 준비가 되지 않은 Pod를 Service의 요청 전달 대상에서 제외하는 기능이다.

## 5. Liveness Probe

- 정상 검사 경로: /healthz
- 잘못된 검사 경로: /devops

kubectl patch 명령어로 검사 경로를 일부러 잘못 설정하였다.

404 오류가 발생하였으며 컨테이너의 RESTARTS가 증가하는 것을 확인하였다.

정상적인 deployment.yaml을 다시 적용하여 검사 경로를 /healthz로 복구하였다.

복구 후 방명록 Pod 2개가 모두 Running 상태이며 재시작 횟수는 0회였다.

## 6. 트러블슈팅 3단 루틴

1. kubectl get pods로 Pod의 현재 상태를 확인한다.
2. kubectl describe pod로 Events에 나타나는 오류 메시지를 확인한다.
3. kubectl logs로 프로그램 내부에서 발생한 오류를 확인한다.

컨테이너가 반복적으로 종료된다면 kubectl logs --previous를 사용하여 이전 실행 로그를 확인한다.

## 7. 느낀 점

이번 실습을 통해 프로그램이 실행 중인 것과 정상적으로 요청을 처리할 수 있는 것은 다르다는 것을 알게 되었다.

특히 Liveness Probe의 경로를 잘못 설정했을 때 컨테이너가 반복적으로 재시작되는 것을 직접 확인하였다.

오류가 발생하면 무조건 다시 실행하는 것이 아니라 상태와 이벤트, 로그를 순서대로 확인하여 원인을 찾는 것이 중요하다고 느꼈다.
