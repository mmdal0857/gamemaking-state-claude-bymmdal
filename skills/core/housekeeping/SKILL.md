---
name: housekeeping
description: CLAUDE.md·스킬·메모리 파일 일괄 정리. 대화 학습 내용을 반영하고 오래된 항목을 삭제한다. /housekeeping 또는 "정리해줘", "housekeeping" 발화 시 실행.
---

# Housekeeping — MD / Skill / Memory 일괄 정리

## 개요

여섯 단계를 순서대로 정리한다. 각 단계마다 실제로 변경된 내용을 사용자에게 요약한다.

---

## Step 1: Rules 파일 점검 및 라우팅

프로젝트 루트의 `.claude/rules/` 디렉토리를 확인한다.

### 1-A. 기존 rules 파일 갱신

`.claude/rules/*.md` 파일이 존재하면 각 파일을 읽고, 이번 대화에서 발견한 규칙·패턴·주의사항 중 해당 파일의 주제에 맞는 것을 추가한다.

| rules 파일 예시 | 추가할 내용 유형 |
|----------------|----------------|
| `gameplay-rules.md` | 코드 품질, 카드·전투 로직, 드래그 패턴, 게임플레이 아키텍처 |
| `asset-pipeline-rules.md` | Editor 스크립트, UI 규칙, SQLite, 폰트, 색상 상수 |
| `collab-workflow.md` | 협업 절차, 경로 보정 |

### 1-B. 신규 규칙 라우팅 결정

이번 대화의 신규 규칙을 아래 기준으로 배치한다:

- **기존 rules 파일에 맞는 주제** → 해당 rules 파일에 추가 (CLAUDE.md에는 추가하지 않음)
- **구조·커맨드·경로처럼 즉시 참조하는 것** → CLAUDE.md에 직접 추가
- **전역 적용 규칙 (Unity, Windows 환경 등)** → `~/.claude/CLAUDE.md`에 추가

### 1-C. CLAUDE.md 100줄 초과 시 분리 제안

`wc -l CLAUDE.md`로 줄 수 확인 후 100줄을 넘으면:

1. 분리 가능한 섹션 식별 (코드 품질·Editor 규칙 등 상세 규칙 블록)
2. 적절한 rules 파일명 제안 (없으면 신규 생성)
3. 해당 섹션을 rules 파일로 이동하고 CLAUDE.md 끝에 `@.claude/rules/<파일명>` import 추가
4. rules 디렉토리가 없으면 `mkdir -p .claude/rules` 실행

---

## Step 2: CLAUDE.md 갱신

`claude-md-management:revise-claude-md` 스킬을 Skill 도구로 호출한다.

- Step 1에서 rules 파일로 라우팅되지 않은 신규 내용만 반영한다.
- 이미 문서화된 내용의 중복은 제거한다.
- 프로젝트 루트의 CLAUDE.md와 `~/.claude/CLAUDE.md` 모두 대상이다.

---

## Step 2.5: Wiki Sync Check

`docs/wiki/` 가 존재하는 프로젝트에서만 실행한다. 없으면 skip.

### 판단 기준

`git log`로 이번 세션 커밋을 확인한 뒤 아래 기준으로 wiki 업데이트 필요 여부를 판단한다:

| 변경 유형 | Wiki 업데이트 |
|-----------|--------------|
| 새 기능·컴포넌트·시스템 추가 | **필요** — 관련 도메인 페이지 갱신 |
| 아키텍처·데이터 구조 변경 | **필요** — architecture 또는 pipeline 페이지 갱신 |
| 버그픽스·리팩터 (동작 변화 없음) | skip |
| docs·housekeeping·wiki 작업만 | skip |

### 절차 (업데이트 필요 시)

1. 변경된 코드·스펙을 읽어 어떤 wiki 도메인에 영향을 주는지 파악
2. 영향 받는 페이지만 갱신 (`docs/wiki/<domain>/<page>.md`)
   - 기존 페이지 수정 우선 — 새 페이지는 꼭 필요한 경우만 생성
   - `last_updated` 날짜 갱신 필수
3. `node scripts/generate-wiki-index.js` 실행 (새 페이지 생성 시에만)
4. 변경된 wiki 파일을 Step 5 Git 커밋에 포함

### skip 판단 시

완료 보고에 `skip — <이유>` 한 줄만 기재한다.

---

## Step 3: Memory 정리

메모리 디렉토리 (`~/.claude/projects/<project-slug>/memory/`) 의 모든 `.md` 파일을 검토한다.

### 정리 기준

| 상태 | 처리 |
|------|------|
| 내용이 CLAUDE.md에 이미 문서화됨 | 메모리 파일 삭제 + MEMORY.md 항목 제거 |
| 구현 완료·해결된 project 메모리 | 삭제 (git log가 권위) |
| feedback 메모리 중 적용 범위가 너무 좁거나 일회성 | 삭제 |
| 날짜 기반 내용 중 현재와 맞지 않는 것 | 업데이트 또는 삭제 |
| 여전히 유효한 내용 | 유지 |

### 절차
1. `MEMORY.md` 읽기 — 전체 항목 파악
2. 각 메모리 파일 내용 확인
3. 삭제 대상: 파일 삭제 + MEMORY.md 해당 라인 제거
4. 업데이트 대상: Edit 도구로 내용 수정
5. MEMORY.md의 `currentDate` 항목 오늘 날짜로 갱신

---

## Step 4: Skill 파일 검토

`~/.claude/skills/` 디렉토리의 사용자 정의 스킬을 검토한다.

### 정리 기준

- **내용이 오래됨**: 프로젝트 변경으로 맞지 않는 경로·명령어·설정 → 업데이트
- **CLAUDE.md와 중복**: 스킬에서 간단한 포인터로 대체 가능하면 축소
- **플러그인 제공 스킬과 충돌**: 사용자 스킬이 불필요해진 경우 삭제 검토

대부분의 스킬은 유지 대상이므로 보수적으로 판단한다. **삭제 전 사용자에게 확인한다.**

---

## Step 5: Git 커밋 정리

프로젝트 저장소(`git status`)를 확인하고 미커밋 변경사항을 정리한다.

### 절차

1. `git status` — 변경 파일 목록 파악
2. `git diff HEAD` — 변경 내용 요약 확인
3. `git log --oneline -5` — 최근 커밋 스타일 파악
4. 커밋할 내용이 있으면 논리적 단위로 묶어 커밋 메시지 초안 작성
5. 사용자에게 커밋 메시지 확인 후 실행

### 커밋 규칙

- 한 커밋에 논리적으로 관련된 변경사항만 묶는다
- housekeeping 결과물(CLAUDE.md 갱신 등)은 `docs: ...` 또는 `chore: ...` 접두사 사용
- 버그픽스·기능 변경이 섞여 있으면 분리 커밋 제안
- 커밋 전 사용자 승인 필수

---

## 완료 보고

여섯 단계 완료 후 아래 형식으로 보고한다:

```
## Housekeeping 완료

### Rules 파일 (.claude/rules/)
- 추가: gameplay-rules.md — ...
- 신규 생성: ...
- 변경 없음: ...

### CLAUDE.md
- 추가: ...
- 삭제 (rules로 이동): ...

### Wiki Sync
- 갱신: architecture/event-bus.md — ...
- skip — 이번 세션 docs/housekeeping 작업만

### Memory (X개 검토)
- 삭제: foo.md, bar.md
- 업데이트: baz.md

### Skills
- 업데이트: ...
- 변경 없음: ...

### Git
- 커밋: <hash> <message>
- 변경 없음: ...
```
