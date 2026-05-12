---
name: feedback_plan_review
description: 플랜 작성 후 반드시 다수 회 검토를 거쳐 버그를 사전에 잡을 것
type: feedback
---

플랜 작성 후 구현 전에 최소 2회 이상 독립적으로 검토할 것.

**Why:** unity-cli 플랜 작성 시 3회 검토를 거치면서 매 회 실제 버그가 발견됨:
- 1차: `set -e` + `wait` 충돌, `PROJECT_PATH_WIN` 하드코딩, `EditorApplication.Exit()` 미호출 이슈
- 2차: `-logFile` unix 경로 Windows Unity.exe에 전달 버그, `extra_args` 빈 배열 → 빈 문자열 인수 전달 버그
- 이 버그들은 실제 실행 시 디버깅이 어려운 종류였음

**How to apply:**
- 플랜 완성 후 → 1차 자체 검토 (명백한 버그, 하드코딩, 플랫폼 차이)
- 1차 수정 후 → 2차 검토 (실행 흐름 시뮬레이션, 엣지케이스)
- 검토 시 집중 포인트:
  - `set -e`/`set -o pipefail`과 서브프로세스/함수 반환값 상호작용
  - OS별 경로 형식 차이 (unix ↔ Windows)
  - 배열/인수 확장의 빈 값 처리
  - 외부 프로세스 종료 코드 캡처 방식
