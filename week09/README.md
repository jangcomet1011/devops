# 9주차 - 쿠버네티스

## 1. 실습 환경

- WSL Ubuntu
- Docker
- kubectl
- minikube

## 2. 쿠버네티스 클러스터 실행

minikube를 이용하여 쿠버네티스 클러스터를 구축하였다.

사용 명령어:

    minikube start --driver=docker
    kubectl get nodes

## 3. Pod 생성 및 자가 치유

Deployment를 이용하여 Nginx Pod를 3개 생성하였다.

    kubectl create deployment mynginx --image=nginx --replicas=3
    kubectl get pods -w

Pod를 삭제한 후 새로운 Pod가 자동으로 생성되는 자가 치유 기능을 실습하였다.

## 4. 방명록 이미지 배포

사용 이미지:

    ghcr.io/jangcomet1011/guestbook:v2

포트 포워딩:

    kubectl port-forward deployment/guestbook 8080:5000

브라우저에서 localhost:8080으로 접속하여 방명록이 정상적으로 실행되는 것을 확인하였다.

## 5. 선언형의 의미

선언형은 작업 방법을 하나씩 지시하는 것이 아니라 원하는 최종 상태를 지정하면 시스템이 해당 상태를 유지하도록 하는 방식이다.

## 6. 오류 및 해결 방법

오류: ImagePullBackOff

원인: Deployment에서 v1 이미지를 사용하도록 설정했지만 실제 보유한 이미지의 태그는 v2였다.

해결 방법: Deployment에서 사용하는 이미지의 태그를 v2로 변경하였다.

결과: 방명록 Pod가 실행되었으며 브라우저에서 정상적으로 접속할 수 있었다.
