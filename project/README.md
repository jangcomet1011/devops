# 202544092 장혜성 DevOps 최종 프로젝트

## 1. 프로젝트 개요

- 프로젝트명: 장혜성의 방명록 CI/CD
- 개발 환경: WSL2, Ubuntu, Minikube
- 프로젝트 목적: 방명록 애플리케이션을 활용하여 컨테이너 실행부터 CI/CD, GitOps, 모니터링까지 DevOps 파이프라인을 구축한다.

## 2. 사용 기술 및 도구

| 기술 | 사용 목적 |
|---|---|
| Git / GitHub | 소스 코드 및 변경 이력 관리 |
| Docker | 애플리케이션 이미지 생성 및 컨테이너 실행 |
| Docker Compose | 여러 컨테이너의 통합 관리 |
| Kubernetes | 컨테이너 배포, 확장 및 장애 복구 |
| Redis | 방명록 데이터 저장 |
| GitHub Actions | 코드 검사, 테스트, 이미지 빌드 및 푸시 자동화 |
| GHCR | 컨테이너 이미지 저장 및 버전 관리 |
| Argo CD | Git 저장소 기반 자동 배포 및 상태 동기화 |
| Prometheus | 시스템 및 애플리케이션 메트릭 수집 |
| Grafana | CPU 및 메모리 사용량 시각화 |

## 3. CI/CD 파이프라인

소스 코드 수정 → GitHub Push → Pull Request → GitHub Actions 검사 및 테스트 → main 병합 → Docker 이미지 빌드 및 GHCR 푸시 → Deployment 이미지 태그 변경 및 PR 병합 → Argo CD 동기화 → Kubernetes 배포

배포된 애플리케이션의 상태는 Prometheus와 Grafana를 사용하여 확인하였다.

## 4. 설정 변경 및 실습 결과

| 항목 | 변경 내용 |
|---|---|
| APP_TITLE | 장혜성의 방명록 (k8s) |
| 최종 화면 제목 | 장혜성의 방명록 (k8s) CI/CD |
| replicas | 2개 → 4개 → 2개 |
| NodePort | 30080 → 30081 |
| THEME_COLOR | #e11d48 |
| Liveness Probe | 경로 오류 발생 후 /healthz로 원복 |
| Readiness Probe | /readyz |
| 이미지 태그 | d5d5de4 |
| Argo CD Sync | Synced |
| Argo CD Health | Healthy |
| 데이터 저장소 | Redis |

## 5. 실패 경험 및 해결 과정

### 실패 경험 1. Kubernetes 이미지 다운로드 실패

- 증상: 방명록을 배포했지만 Pod가 정상적으로 실행되지 않았다.
- 확인: kubectl get pods 명령어와 kubectl describe pod 명령어를 통해 이미지 다운로드 관련 오류를 확인하였다.
- 원인: Deployment에서 지정한 v1 이미지 태그를 사용할 수 없었다.
- 조치: docker images 명령어를 통해 사용 가능한 이미지 태그를 확인하고 v2 이미지로 변경하였다.
- 결과: Pod가 정상적으로 실행되었으며 방명록에 접속할 수 있었다.
- 배운 점: 컨테이너를 배포하기 전에 이미지 이름과 태그가 실제로 존재하는지 확인해야 한다는 것을 알게 되었다.

### 실패 경험 2. GitHub Actions 검사 실패 및 PR 병합 제한

- 증상: Pull Request를 생성했지만 GitHub Actions 검사가 실패하여 병합할 수 없었다.
- 확인: gh pr checks --watch 및 gh run view --log-failed 명령어로 검사 결과와 실패 원인을 확인하였다.
- 원인: 정의되지 않은 변수 APP_TITL을 사용하거나, healthz의 응답 상태 코드가 예상값인 200이 아닌 500으로 반환되었다.
- 조치: 잘못된 코드를 수정하고 다시 커밋 및 푸시하여 자동 검사를 실행하였다.
- 결과: 모든 검사가 통과한 후 Pull Request를 병합할 수 있었다.
- 배운 점: CI와 브랜치 보호 규칙을 활용하면 잘못된 코드가 main 브랜치에 반영되는 것을 방지할 수 있다는 것을 알게 되었다.

### 실패 경험 3. NodePort 변경 사항 미반영

- 증상: GitHub에서 NodePort를 30081로 변경했지만 Kubernetes에서는 기존 포트인 30080이 표시되었다.
- 확인: git log, kubectl get svc guestbook, kubectl get applications -n argocd 명령어를 사용하였다.
- 원인: GitHub의 변경 사항이 실제 Kubernetes 환경에 반영되기까지 시간 차이가 있었다.
- 조치: Argo CD의 동기화 상태와 최신 커밋을 확인하고 다시 Service 상태를 조회하였다.
- 결과: NodePort가 30081로 변경되었으며 Argo CD의 Synced, Healthy 상태를 확인하였다.
- 배운 점: GitHub에서 설정을 변경한 것과 실제 운영 환경에 변경 사항이 반영된 것은 다르므로 동기화 상태까지 확인해야 한다는 것을 알게 되었다.

## 6. 모니터링 결과

Prometheus와 Grafana를 활용하여 방명록 Pod의 CPU 및 메모리 사용량을 확인하였다.

부하를 발생시키기 전과 후의 CPU 사용량 변화를 비교하였으며, 요청이 증가함에 따라 CPU 사용량이 증가하는 것을 확인하였다.

또한 kubectl logs 명령어를 사용하여 HTTP 요청 및 Probe 응답 상태를 확인하였다.

## 7. 프로젝트를 진행하면서 느낀 점

처음에는 Docker, Kubernetes, GitHub Actions, Argo CD를 각각 사용하는 이유를 이해하기 어려웠다. 하지만 프로젝트를 진행하면서 각 도구가 서로 연결되어 하나의 배포 파이프라인을 구성한다는 것을 이해하게 되었다.

Docker와 Docker Compose를 사용하면서 애플리케이션 실행 환경을 일관되게 관리할 수 있다는 점을 알게 되었다.

Kubernetes를 사용하면서 컨테이너의 개수를 쉽게 조절할 수 있고, 장애가 발생했을 때 자동으로 복구할 수 있다는 점이 인상 깊었다.

GitHub Actions를 사용하면서 잘못된 코드를 자동으로 검사하고 배포 전에 문제를 발견할 수 있다는 장점을 경험하였다.

Argo CD를 사용하면서 Git 저장소의 설정을 기준으로 실제 배포 환경을 관리하고, 변경 사항을 자동으로 반영할 수 있다는 것을 알게 되었다.

특히 오류가 발생했을 때 무작정 명령어를 다시 실행하는 것보다 로그와 상태를 확인하여 원인을 파악하는 과정이 중요하다는 것을 배웠다.

## 8. 다시 프로젝트를 진행한다면

- 실습 단계마다 실행 결과와 오류 메시지를 기록하겠다.
- 배포 전에 이미지 이름과 태그를 확인하겠다.
- 코드 작성 초기부터 테스트와 CI 파이프라인을 구성하겠다.
- 설정 변경 후 GitHub와 Kubernetes의 상태가 일치하는지 확인하겠다.
- 모니터링 도구를 활용하여 애플리케이션의 상태를 지속적으로 확인하겠다.

## 9. 최종 결과

13주차까지의 DevOps 실습을 완료하였으며, 방명록 애플리케이션의 컨테이너화, Kubernetes 배포, CI/CD 파이프라인, GitOps 및 모니터링 환경을 구축하였다.
