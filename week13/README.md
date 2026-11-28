# 13주차 - GitOps

## 학습 목표

- GitOps의 개념과 Pull 방식 배포 이해
- Argo CD를 이용한 자동 동기화
- SelfHeal과 Prune 기능 이해
- GitHub Actions와 Argo CD 연동
- Kubernetes 모니터링 환경 구축

## 실습 내용

### 1. Argo CD 설치

- Minikube에 Argo CD 설치
- 포트 포워딩을 통한 웹 UI 접속
- Guestbook Application 등록
- Healthy 및 Synced 상태 확인

### 2. GitOps 실습

- Git의 replicas 값을 4로 변경하여 자동 배포 확인
- kubectl scale을 통한 상태 변경 및 SelfHeal 확인
- git revert를 통한 이전 상태 복구
- hello ConfigMap 생성 및 Prune을 통한 자동 삭제

### 3. CI/CD 연동

- 방명록 제목에 CI/CD 문구 추가
- GitHub Actions를 통한 자동 이미지 빌드
- GHCR 이미지 태그 d5d5de4 확인
- deployment.yaml 이미지 태그 변경
- Argo CD 자동 배포 및 웹페이지 변경 확인

### 4. 모니터링

- metrics-server 설치
- kubectl top nodes 및 kubectl top pods 실행
- Helm을 이용한 Prometheus 및 Grafana 설치
- Pod별 CPU 및 메모리 사용량 확인
- 부하 발생 전후 CPU 사용량 비교
- kubectl logs를 이용한 로그 확인

## 실습 결과

| 항목 | 결과 |
|---|---|
| Argo CD | Healthy / Synced |
| Git 변경 자동 반영 | 성공 |
| SelfHeal | 성공 |
| Git Revert | 성공 |
| Prune | 성공 |
| CI/CD 연동 | 성공 |
| metrics-server | 정상 동작 |
| Grafana | 메트릭 시각화 성공 |
| 부하 테스트 | CPU 사용량 증가 확인 |
| 로그 확인 | HTTP 200 응답 확인 |

## 학습 소감

GitOps 실습을 통해 Git에 기록된 설정을 기준으로 Kubernetes의 상태를 자동으로 관리할 수 있다는 것을 배웠다. GitHub Actions와 Argo CD를 연동하여 코드 검사부터 이미지 빌드 및 배포까지 이어지는 CI/CD 과정을 이해하였다. 또한 Prometheus와 Grafana를 활용하여 애플리케이션의 자원 사용량을 확인하고 운영 상태를 모니터링하는 방법을 학습하였다.
