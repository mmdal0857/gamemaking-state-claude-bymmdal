# 협업 워크플로우 (Collaboration Workflow)

`collab/` 폴더에 새로운 태스크 문서(예: `gemini_task.md`)가 생성되거나 업데이트된 경우의 표준 절차입니다.

1. **태스크 수령**: `collab/` 폴더 내 최신 태스크 파일을 정독하여 목적과 대상 파일을 파악한다.
2. **경로 실재 여부 검증**: 태스크 내 정의된 파일 경로가 실제 워크스페이스에 존재하는지 먼저 확인한다.
3. **경로 보정**: 메인 CLAUDE.md의 경로 보정 규칙에 따라 경로 불일치를 자동 해결한다.
4. **분석 및 실행**: `task.md`를 생성하여 단계를 쪼개고, 각 단계 완료 후 결과물을 중간 저장한다.
5. **완료 보고**: 지정된 출력 경로에 최종 문서를 생성하고 사용자에게 보고한다.
6. **지식 동기화 (Wiki Sync)**: `collab/`에서의 논의가 의사결정에 도달하면, 핵심 지식을 `docs/wiki/`의 기존 문서에 업데이트하거나 새 위키 문서를 생성하여 'AI Second Brain'을 최신화한다. (Update Over Create 원칙 준수)

# Gemma 로컬 AI 협업

로컬 AI(Gemma4)를 활용한 협업 워크플로우. 스킬: `gemma-collab`.

## 백엔드 선택
- **LM Studio 26B** (`scripts/gemma_lm.py`) — 고품질 코드리뷰·번역·생성. GPU Vulkan ~25 tok/s. 서버 `http://127.0.0.1:1234` 필요
- **Ollama 8B** (`scripts/gemma.py`) — 빠른 단순 작업. ~31 tok/s CPU

## LM Studio JSON 응답 파싱 패턴
- **자동 감지 재시도**: `response_format: {"type": "json_object"}` 포함해 첫 요청 → 400/422 수신 시 모듈 레벨 플래그(`_lm_studio_json_format_supported = False`)를 False로 설정 후 파라미터 없이 즉시 재시도. 이후 요청은 플래그 기준으로 처음부터 최적 경로 선택
- **gemma-4 미지원 확인됨**: `google/gemma-4-26b-a4b`는 `response_format` 미지원 — 첫 호출에서 한 번만 오버헤드 발생
- **코드펜스 fallback**: `_extract_json()` — `text.split("\n",1)[-1]` → `text.rsplit("```",1)[0].strip()` 후 `json.loads`
- **디버그 출력**: `content[:300]` 원문 출력으로 파싱 실패 원인 즉시 파악 가능

## 프로젝트 컨텍스트 주입
```bash
python3 scripts/gemma_lm.py "질문" --context docs/gemma-context.md
python3 scripts/gemma_lm.py "질문" --context docs/gemma-context.md --file <대상파일>
```
- `docs/gemma-context.md` — 프로젝트 규칙·패턴 요약 (Gemma 학습용)

## Workflow 분류
- **Q** (코드리뷰): Claude 구현 완료 → Gemma 2nd opinion → Claude CLAUDE.md 기준 필터링
- **G** (생성): Claude 스펙 → Gemma 보일러플레이트 → Claude 규칙 위반 수정 후 적용
- **L** (번역): ko 원본 → Gemma JSON 번역 → Claude DB 삽입
- **S** (요약): 긴 문서 → Gemma 요약 → Claude 판단

## LM Studio 컨텍스트 설정
- 기본 4096 → 긴 파일 리뷰 시 16384 이상으로 변경 필요
- My Models → 모델 선택 → Context Length → Eject 후 재로드

# Git Commit Convention (커밋 로그 컨벤션)

프로젝트 코드 및 문서 이력 관리의 일관성을 위해 Conventional Commits 방식의 로그 패턴을 준수합니다.

## 커밋 메시지 구조
`<Type>([Scope]): <Summary>`

- **feat**: 새로운 기능 구축 및 핵심 로직 추가 (ex: `feat(ui/map): 맵 UI 구현`)
- **fix**: 버그 및 예외 상황 수정 (ex: `fix(graphify): 에러 조치`)
- **docs**: 문서 갱신 (위키 갱신, 기획안, `docs(spec)` 등)
- **chore**: 단순 잡일, 빌드/의존성 변경, 스크립트 수정, 에셋 정리
- **refactor**: 코드 및 시스템 구조 개선 (동작/기능의 변화 없음)
- **test**: 에디터 및 플레이 환경의 테스트 코드 추가
- **assets**: 아트 이미지, 폰트, 오디오 등 리소스 갱신

## 추천 스코프 (Scope) 목록

| 스코프 | 대상 도메인 |
|--------|------------|
| `core` | GameManager·BattleManager·Repository·EventBus·싱글톤·MainThreadDispatcher 등 Core/ 하위 전체 |
| `ui` | UI 패널·CardView·팝업·씬 UI 컴포넌트 |
| `ui/map` | 만칼라 맵 전용 UI (MancalaMapPanel, MapPitView 등) |
| `map` | 만칼라 맵 로직 (MancalaMapBoard, EvolutionCard 등) |
| `battle` | 전투 관련 컴포넌트 (BattlePanel, 전투 이펙트 등) — 신규 시스템 추가 시만 사용 |
| `ai` | EnemyBrain·Sentis·BehaviorGraph 등 AI 도메인 |
| `data` | Repository·SQLite·NarrativeRepository 등 DB 계층 — 신규 시스템 추가 시만 사용 |
| `editor` | Editor 자동화 스크립트, 씬 오브젝트 배치 커밋 포함 |
| `scripts` | Python/Node 빌드·생성 스크립트 |
| `graphify` | 지식 그래프 관련 |
| `localization` | 로컬라이제이션 DB·키 관리 |
| `intro` | 인트로 씬 (Boot·Lore·Title) |
| `spec` | 기획·스펙 문서 |

### 비표준 스코프 매핑 (사용 자제)

아래 스코프는 의미 전달에는 문제없으나 표준 범위 밖이므로 가급적 위 목록에서 대안을 선택한다:

| 비표준 | 권장 대안 | 이유 |
|--------|-----------|------|
| `(scene)` | `(editor)` | Editor 스크립트로 씬 오브젝트 배치하는 작업 |
| `(events)` | `(core)` | EventBus 이벤트 타입 추가는 Core 도메인 |
| `(battle)` (데이터·로직 변경) | `(core)` | BattleManager·EnemyUnit은 Core/ 하위 |

> **팁**: 작업을 완료하고 커밋할 때 목적과 스코프를 명확하게 구분하여 작성합니다. 여러 파일에 걸친 변경일 경우 가장 핵심이 되는 도메인을 스코프로 명시합니다.
