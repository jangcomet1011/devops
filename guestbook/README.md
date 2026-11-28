# 방명록 (Guestbook)

이름과 메시지를 남기면 목록에 쌓이고, 방문자 수를 세는 간단한 웹 앱입니다.

---

## 이 앱이 하는 일

- 이름과 메시지를 남기는 방명록
- 방문자 수 카운트
- 화면에 hostname 표시

## 이 앱의 두 가지 모드

| 모드 | 조건 | 저장 위치 |
|---|---|---|
| **메모리 모드** | `REDIS_HOST` 환경변수 없음 | 프로세스 메모리 (재시작하면 사라짐) |
| **Redis 모드** | `REDIS_HOST` 환경변수 있음 | Redis (영구 저장) |

---

## Docker로 실행하기

```bash
# 이미지 빌드
docker build -t guestbook:v1 .

# 실행 (메모리 모드)
docker run -d -p 8080:5000 --name guestbook guestbook:v1

# 접속
# → http://localhost:8080

# 로그 보기 / 내부 들어가기 / 정리
docker logs guestbook
docker exec -it guestbook sh
docker stop guestbook && docker rm guestbook
```

**환경변수로 커스터마이징**
```bash
docker run -d -p 8080:5000 \
  -e APP_TITLE="홍길동의 방명록" \
  -e THEME_COLOR="#e11d48" \
  guestbook:v1
```

**ghcr.io에 올리기**
```bash
echo $GITHUB_TOKEN | docker login ghcr.io -u 내아이디 --password-stdin
# 또는: gh auth token | docker login ghcr.io -u 내아이디 --password-stdin

docker tag guestbook:v1 ghcr.io/내아이디/guestbook:v1
docker push ghcr.io/내아이디/guestbook:v1
```

**Mac(Apple Silicon)은 멀티 아키텍처로**
```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -t ghcr.io/내아이디/guestbook:v1 --push .
```

**[심화] 이미지 용량 줄이기**
```bash
docker build -t guestbook:fat .
docker build -f Dockerfile.multistage -t guestbook:slim .
docker images | grep guestbook      # 용량 비교!
```

## docker compose로 실행하기 (웹 + Redis)

```bash
docker compose up -d        # 두 컨테이너가 함께 뜬다
docker compose ps
docker compose logs -f web
# → http://localhost:8080

docker compose down         # 종료 (볼륨은 유지)
docker compose down -v      # 볼륨까지 삭제
```

---

## 파일 구조

```
.
├── app.py
├── requirements.txt
├── templates/index.html
├── Dockerfile
├── Dockerfile.multistage     # [심화] 용량 줄이기
└── .dockerignore
```

## 엔드포인트

| 경로 | 설명 |
|---|---|
| `/` | 방명록 화면 |
| `/add` | 글 등록 (POST) |
| `/api/entries` | JSON 목록 |
| `/healthz` | 헬스체크 (항상 200) |
| `/readyz` | 준비 상태 확인 (Redis 연결 안 되면 503) |

## 설정 (환경변수)

| 변수 | 기본값 | 설명 |
|---|---|---|
| `APP_TITLE` | DevOps 방명록 | 화면 제목 |
| `THEME_COLOR` | #DC143C (크림슨) | 테마 색상 |
| `PORT` | 5000 | 리스닝 포트 |
| `REDIS_HOST` | (없음) | 있으면 Redis 모드 |
| `REDIS_PORT` | 6379 | |
| `REDIS_PASSWORD` | (없음) | |
# 방명록 (DevOps)

Python과 Flask를 이용한 방명록 애플리케이션을 개발하고 Docker, Kubernetes, GitHub Actions, Argo CD를 활용하여 CI/CD 및 GitOps 배포 환경을 구축한 프로젝트이다.

## 1. 아키텍처

```mermaid
flowchart TD
    A[코드 수정] --> B[GitHub PR]
    B --> C[GitHub Actions]
    C --> D[Lint 및 테스트]
    D --> E[Docker 이미지 빌드]
    E --> F[GHCR 이미지 게시]
    F --> G[deployment.yaml 이미지 태그 변경]
    G --> H[GitHub main 머지]
    H --> I[Argo CD]
    I --> J[Kubernetes]
    K[사용자 브라우저] --> L[Guestbook Service]
    J --> L
    L --> M[Guestbook Pod 1]
    L --> N[Guestbook Pod 2]
    O[ConfigMap / Secret] --> M
    O --> N
    M --> P[Redis Service]
    N --> P
    P --> Q[Redis Pod]
    J --> R[Prometheus]
    R --> S[Grafana]
```

## 2. 기술 스택

| 기술 | 역할 |
|---|---|
| Python / Flask | 방명록 웹 애플리케이션 |
| Redis | 방명록 데이터 저장 |
| Nginx | Docker Compose 환경의 리버스 프록시 |
| Git / GitHub | 버전 관리 및 협업 |
| Docker | 컨테이너 이미지 생성 |
| Docker Compose | 다중 컨테이너 관리 |
| Kubernetes / Minikube | 컨테이너 배포 및 운영 |
| GitHub Actions | 코드 검사, 테스트, 이미지 빌드 |
| GHCR | 컨테이너 이미지 저장소 |
| Argo CD | GitOps 기반 자동 배포 |
| Helm | Kubernetes 패키지 관리 |
| Prometheus | 메트릭 수집 |
| Grafana | 모니터링 및 시각화 |

## 3. 실행 방법

### Kubernetes 환경 실행

Docker, Minikube, kubectl, GitHub CLI가 설치되어 있어야 한다.

```bash
minikube start --driver=docker

gh repo clone jangcomet1011/devops
cd devops/guestbook

cp k8s/secret.yaml.example k8s/secret.yaml
```

secret.yaml에 실습 환경에서 사용할 Redis 비밀번호를 설정한다.

```bash
kubectl apply -f k8s/
kubectl get pods
kubectl get svc
minikube service guestbook
```

Guestbook Pod 2개와 Redis Pod 1개가 정상적으로 실행되는지 확인한다.

### Argo CD 실행

```bash
kubectl create namespace argocd

kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

kubectl get pods -n argocd

cd ..
kubectl apply -f argocd-application.yaml

kubectl port-forward -n argocd svc/argocd-server 8443:443
```

브라우저에서 https://localhost:8443에 접속한다.

Application의 Healthy 및 Synced 상태를 확인한다.

## 4. 배포 절차

1. 애플리케이션 코드를 수정한다.
2. 작업 브랜치에서 commit 및 push를 수행한다.
3. Pull Request를 생성한다.
4. GitHub Actions에서 Lint와 단위 테스트를 실행한다.
5. 검사에 성공하면 main 브랜치에 머지한다.
6. Docker 이미지를 빌드하여 GHCR에 게시한다.
7. deployment.yaml의 이미지 태그를 변경한다.
8. 새로운 PR을 생성하고 main에 머지한다.
9. Argo CD가 Git 변경 사항을 감지하여 Kubernetes에 반영한다.
10. Grafana에서 CPU와 메모리 사용량을 확인한다.

## 5. 설정

### ConfigMap

- APP_TITLE: 방명록 제목
- THEME_COLOR: 화면 테마 색상
- REDIS_HOST: Redis 서비스 이름
- REDIS_PORT: Redis 포트

### Secret

- REDIS_PASSWORD: Redis 접속 비밀번호
- 실제 Secret 파일은 Git에 업로드하지 않는다.
- secret.yaml.example을 통해 설정 예시를 제공한다.

### Probe

- Liveness Probe: /healthz
- Readiness Probe: /readyz

### Resources

- CPU Requests: 100m
- CPU Limits: 500m
- Memory Requests: 64Mi
- Memory Limits: 128Mi

### GitOps 설정

- Automated Sync: 자동 동기화
- SelfHeal: Git과 다른 클러스터 상태 자동 복구
- Prune: Git에서 삭제된 리소스 자동 제거

## 6. 트러블슈팅 기록

### 1. Liveness Probe 실패

- 증상: Guestbook 컨테이너가 반복적으로 재시작됨.
- 확인: kubectl describe pod 명령어로 이벤트 확인.
- 원인: 잘못된 /devops 경로에서 HTTP 404 발생.
- 조치: Liveness Probe 경로를 /healthz로 복구.
- 결과: Pod 정상 실행 확인.

### 2. CI 문법 오류

- 증상: GitHub Actions 검사 실패.
- 확인: gh run view --log-failed 실행.
- 원인: 잘못된 Python 함수 선언.
- 조치: 문법 오류 수정.
- 결과: Lint 검사 통과.

### 3. CI 동작 테스트 실패

- 증상: test_health 테스트 실패.
- 확인: GitHub Actions 실패 로그 확인.
- 원인: /healthz가 HTTP 200 대신 500을 반환함.
- 조치: 정상 응답으로 복구.
- 결과: 단위 테스트 통과.

### 4. Branch Protection

- 증상: CI 검사에 실패한 PR을 머지할 수 없음.
- 확인: GitHub PR의 Required Status Check 확인.
- 원인: 필수 CI 검사를 통과하지 못함.
- 조치: 오류 수정 후 다시 push.
- 결과: 검사 통과 후 머지 가능.

### 5. GitOps 상태 불일치

- 증상: kubectl scale로 변경한 Pod 개수가 유지되지 않음.
- 확인: kubectl get deployment 및 Argo CD 상태 확인.
- 원인: Git에 선언된 상태와 실제 클러스터 상태가 다름.
- 조치: Git의 deployment.yaml에서 replicas를 변경.
- 결과: Argo CD가 Git에 선언된 상태로 자동 동기화.

### 6. 모니터링 데이터 조회 실패

- 증상: metrics-server의 READY 상태가 0/1로 표시됨.
- 확인: kubectl get pods -n kube-system 실행.
- 원인: metrics-server 초기 준비 중.
- 조치: 준비가 완료될 때까지 대기.
- 결과: kubectl top nodes 및 kubectl top pods 정상 실행.

## 7. 모니터링 결과

Grafana를 이용하여 Guestbook Pod에 부하를 발생시키기 전후의 자원 사용량을 비교하였다.

| 항목 | 부하 발생 전 | 부하 발생 후 |
|---|---:|---:|
| CPU | 0.467m | 49.7m |
| 메모리 | 28.7MiB | 27.3MiB |
| CPU Throttling | 0% | 0% |

부하 발생 후 CPU 사용량이 약 106배 증가하였으며, CPU 및 메모리 사용량은 설정된 Limits 이내였다.

## 8. 프로젝트 결과

GitHub Actions를 이용한 지속적 통합(CI), Argo CD를 이용한 지속적 배포(CD), Kubernetes의 자가 치유 및 롤링 업데이트, Prometheus와 Grafana를 이용한 모니터링 환경을 구축하였다.
