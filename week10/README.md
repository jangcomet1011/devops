# 10주차 쿠버네티스 배포와 서비스

## 1. Deployment 배포
- deployment.yaml 파일 작성
- guestbook:v1 이미지 사용
- replicas를 2로 설정하여 Pod 2개 실행

## 2. Service 생성
- service.yaml 파일 작성
- NodePort 방식 사용
- port: 80
- targetPort: 5000
- nodePort: 30080
- minikube service 명령어를 사용하여 방명록 접속

## 3. 로드밸런싱 확인
브라우저를 새로고침하여 서로 다른 Pod에 접속되는 것을 확인하였다.

- guestbook-69bbf7786b-qrsnc
- guestbook-69bbf7786b-mxvvk

각 Pod가 Memory에 데이터를 따로 저장하기 때문에 방명록 글이 나타났다 사라지는 현상이 발생하였다.

## 4. 스케일링
kubectl scale deployment guestbook --replicas=5 명령어를 사용하여 Pod를 5개로 늘렸다.

5개의 Pod가 모두 Running 상태인 것을 확인하였다.

## 5. 자가 치유
Pod 하나를 강제로 삭제한 후 자동으로 새로운 Pod가 생성되는 것을 확인하였다.

- 삭제한 Pod: guestbook-69bbf7786b-4k7k7
- 생성된 Pod: guestbook-69bbf7786b-dqfdq
- 복구 후 Pod 개수: 5개

## 6. 롤링 업데이트
guestbook:v1에서 guestbook:v2로 이미지를 변경하였다.

새로운 ReplicaSet을 통해 기존 Pod가 새로운 Pod로 교체되는 롤링 업데이트 방식을 실습하였다.

## 7. 롤백
kubectl rollout undo deployment/guestbook 명령어를 사용하여 이전 v1 버전으로 복구하였다.

## 8. 실습 소감
Deployment를 이용하면 Pod의 개수를 유지하고 장애 발생 시 자동으로 복구할 수 있다는 것을 알게 되었다. 또한 Service를 통해 여러 Pod에 요청을 분배하고 롤링 업데이트와 롤백을 통해 프로그램의 버전을 관리할 수 있다는 것을 배웠다.
