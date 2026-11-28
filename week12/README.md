# 12주차 - 깃허브 액션

## 1. 실습 목표

- GitHub Actions를 이용한 CI 파이프라인 구축
- 코드 자동 검사 및 Docker 이미지 자동 빌드
- GHCR에 이미지 자동 푸시
- 브랜치 보호 규칙을 이용한 main 브랜치 보호

## 2. 실습 내용

### CI 파이프라인 구축

- .github/workflows/build.yml 작성
- 문법 검사, Ruff 린트 검사, 앱 동작 테스트 설정
- PR 생성 시 자동 검사 및 이미지 빌드 확인
- main 병합 후 GHCR에 이미지 자동 게시 확인
- 커밋 해시를 이용한 이미지 태그 확인

### 쿠버네티스 배포

- GitHub Actions에서 생성된 새 이미지 사용
- kubectl 명령어를 이용하여 이미지 변경
- 방명록 웹페이지 변경 사항 확인

## 3. 오류 검출 실험

| 실험 | 오류 내용 | 결과 |
|---|---|---|
| 문법 오류 | def broken(: | 문법 오류 검출 |
| 린트 오류 | print(APP_TITL) | F821 오류 검출 |
| 동작 오류 | /healthz에서 500 반환 | AssertionError: 500 != 200 |

세 가지 오류를 발생시킨 후 GitHub Actions가 오류를 검출하고 다음 작업을 중단하는 것을 확인하였다.

## 4. 브랜치 보호 규칙

- Ruleset 이름: protect-main
- 적용 대상: main
- Require a pull request before merging 설정
- Require status checks to pass 설정
- 필수 검사: build
- Required approvals: 0

### 실험 결과

- main 브랜치 직접 push 차단 확인
- 잘못된 코드의 PR 병합 버튼 비활성화 확인
- 코드 복구 후 CI 검사 성공 확인
- 검사 성공 후 PR 병합 가능 확인

## 5. 배운 점 및 느낀 점

기존에는 코드를 수정한 후 직접 검사하고 Docker 이미지를 빌드해야 했지만, GitHub Actions를 이용하면 이러한 작업을 자동화할 수 있다는 것을 알게 되었다.

문법적으로 올바른 코드라도 변수 이름이 잘못되거나 실제 실행 결과가 예상과 다를 수 있기 때문에 문법 검사, 린트 검사, 동작 테스트가 각각 필요하다는 것을 이해하였다.

또한 CI 검사와 브랜치 보호 규칙은 서로 다른 기능이며, 두 기능을 함께 사용해야 잘못된 코드가 main 브랜치에 병합되는 것을 방지할 수 있다는 것을 배웠다.
