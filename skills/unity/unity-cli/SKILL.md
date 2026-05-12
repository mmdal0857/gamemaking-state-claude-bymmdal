---
name: unity-cli
description: Use when running Unity Editor methods from command line — test execution, DB seeding, SO generation, arbitrary static method execution via scripts/unity-cli.sh
---

# Unity CLI Wrapper

`scripts/unity-cli.sh` — Unity Editor를 CLI에서 직접 실행하는 래퍼 스크립트.
프로젝트 루트: `<your-unity-project-root>`

## 서브커맨드

```bash
# EditMode/PlayMode 테스트 실행 (Editor 닫힘 상태 필수)
bash scripts/unity-cli.sh run-tests                             # 전체 EditMode
bash scripts/unity-cli.sh run-tests EditMode CardInstanceTests  # 특정 클래스
bash scripts/unity-cli.sh run-tests PlayMode                    # PlayMode

# DB 시딩 (CardDbSeeder.BuildCardDatabase)
bash scripts/unity-cli.sh seed-db

# DB 전용 카드 → SO 생성 (CardDbSeeder.GenerateSosFromDbOnly)
bash scripts/unity-cli.sh generate-sos

# Dev 카드 → Production 프로모트 (CardDbSeeder.PromoteDevCardsToProduction)
bash scripts/unity-cli.sh promote-cards

# DB 캐시 초기화 (CardDbSeeder.ResetDbCache)
bash scripts/unity-cli.sh reset-cache

# 임의의 Editor static 메서드 실행
bash scripts/unity-cli.sh run ClassName.StaticMethod

# 커맨드 미리보기 (Unity 실행 안 함)
bash scripts/unity-cli.sh --dry-run seed-db

# 도움말
bash scripts/unity-cli.sh help
```

## 환경변수

| 변수 | 설명 | 기본값 |
|---|---|---|
| `UNITY_EXE` | Unity.exe 경로 오버라이드 | `C:/Program Files/Unity/Hub/Editor/<version>/Editor/Unity.exe` |

```bash
UNITY_EXE="D:/Unity/Editor/Unity.exe" bash scripts/unity-cli.sh seed-db
```

## 동작 방식

1. `ProjectSettings/ProjectVersion.txt`에서 Unity 버전 자동 감지 (`6000.2.10f1`)
2. Unity.exe를 백그라운드 실행 (`-batchmode -quit -executeMethod`)
3. 임시 로그 파일을 `tail -f`로 실시간 스트리밍
4. Unity 완료 대기 → 종료 코드 전달

## 주의사항

- Unity Editor 로딩으로 **30~120초** 소요
- `CardDbSeeder`는 `EditorApplication.Exit()` 미호출 → 에러 시에도 exit 0 가능, 로그로 에러 확인 필요
- Windows Git Bash 전용 (`cygpath` 의존)
- batchmode에서 GUI·Physics 불가 — Editor API, 파일 I/O, DB 조작은 모두 가능

## 새 서브커맨드 추가 방법

`Assets/Editor/` 에 `public static` 메서드 추가 후 `scripts/unity-cli.sh`의 `case` 블록에 추가:

```bash
my-command)
    run_unity_method "MyClass.MyStaticMethod" "$@"
    ;;
```

## 한계 및 CLI vs MCP 선택 기준

- **단방향**: 명령 실행 후 로그 확인만 가능 (실시간 씬 쿼리 불가)
- **Editor 열림 시**: `unity-mcp` 스킬 사용 — 씬 조회·컴포넌트 변경·테스트 실행 가능
- **선택 원칙**: Editor 닫힘 → CLI, Editor 열림 → MCP, 불확실 → CLI 먼저
