# LLM Wiki 유지 규칙

`docs/wiki/` 는 LLM이 유지하는 지식 인덱스다.

## 3계층 원칙

1. **Raw** — `docs/superpowers/specs/`, `docs/superpowers/plans/`, 실제 코드. **불변**. Wiki가 raw를 수정하지 않는다.
2. **Wiki** — `docs/wiki/`. LLM이 생성·유지. 목적은 "개념 단위 재질의 비용 절감".
3. **Schema** — 이 파일 + `CLAUDE.md`. LLM이 wiki를 어떻게 만들고 유지할지 정의.

## 도메인 구조

```
docs/wiki/
├── WIKI_INDEX.md       ← 자동 생성 (직접 편집 금지)
├── gameplay/           ← 만칼라, 전투, 카드 이펙트, 보상 흐름
├── architecture/       ← EventBus, Singleton, DB 설계, Repository
├── ui/                 ← CardView, TooltipManager, 씬 흐름, 패널
├── pipeline/           ← CardDbSeeder, 로컬라이제이션, 아트 파이프라인
└── clippings/          ← Obsidian Web Clipper 수집 (외부 raw, 불변)
```

## 페이지 필수 섹션

모든 도메인 페이지는 아래 섹션을 순서대로 포함한다:

```markdown
---
title: "<제목>"
category: "gameplay|architecture|ui|pipeline"
status: "Draft|Stable|Deprecated"
last_updated: YYYY-MM-DD
---

# <제목>

**한 줄 요약**: ...

## 핵심 파일
## 개요
## 규칙·주의사항
## 관련 개념
## 참조 소스
```

## 링크 규약

- 위키 내부 링크: `[텍스트](../domain/page.md)` 상대 경로. `[[wikilink]]` 형식 금지.
- 코드 링크: `[파일명](path/to/file.cs)` 상대 경로.
- `file:///` 절대 경로 금지 — 이식성 파괴.

## Ingest 워크플로우 (새 자료 추가)

### 클리핑 ingest (`docs/wiki/clippings/` 파일 추가 시)
1. `docs/wiki/clippings/<YYYY-MM-DD-slug>.md` 에 저장 (원본 불변).
2. frontmatter: `source`, `clipped`, `domain` 3개 필드 필수.
3. 영향 받는 도메인 페이지의 "참조 소스" 섹션에 링크 추가.
4. `wiki/WIKI_INDEX.md` 갱신: `node scripts/generate-wiki-index.js` 실행.
5. 처리 완료 항목은 `wiki/WIKI_INDEX.md` 상단 log 섹션에 append.

### 코드·스펙 변경 ingest (주요 피처 완료 후 수동)
1. 변경된 코드·specs를 읽는다.
2. 영향 받는 wiki 페이지 본문 갱신.
3. `node scripts/generate-wiki-index.js` 실행.

## Query 워크플로우 (질의)

0. **Graphify 우선**: `graphify-out/GRAPH_REPORT.md` 및 `graph.json`에서 관련 God Node 및 아키텍처 의존성을 먼저 파악한다.
1. `docs/wiki/WIKI_INDEX.md` 에서 관련 페이지 탐색.
2. 해당 페이지만 Read. 부족하면 "참조 소스"를 따라 raw로 내려감.
3. **금지**: 곧바로 `specs/` 나 코드를 grep하는 것. Wiki와 Graph를 먼저 본다.

## Lint 워크플로우 (housekeeping에서 호출)

1. **고아 페이지**: `WIKI_INDEX.md`에 등재되지 않은 `wiki/**/*.md` 탐지 (`node scripts/generate-wiki-index.js`로 재생성하면 자동 해결).
2. **깨진 링크**: wiki 페이지 내 상대 경로 링크의 대상 파일 존재 여부.
3. **`file:///` 잔존**: `grep -r "file:///" docs/wiki/` → 0이어야 함.
4. **stale 참조**: "참조 소스" 섹션의 spec/plan 파일이 삭제·이름 변경됐는지.

## Obsidian 연동

- **Vault 루트**: 프로젝트 루트 (`<your-project-root>/`).
- **Web Clipper 저장 경로**: `docs/wiki/clippings/`.
- **`.obsidian/`**: `.gitignore`에 등록 — 로컬 전용, 커밋 금지.
- **TEMPLATE.md**: `docs/wiki/clippings/TEMPLATE.md` — 인덱스 제외 (스크립트가 자동 skip).

## 수정하지 않을 것

- `WIKI_INDEX.md` 직접 편집 금지 — `node scripts/generate-wiki-index.js`로만 재생성.
- `docs/wiki/clippings/` 원본 파일 수정 금지 — 외부 권위 소스.
- wiki 페이지가 `.claude/rules/*.md` 규칙을 복제하거나 재해석 금지 — 링크·요약만.
- wiki 페이지가 게임 로직·수치를 하드코딩 금지 — 코드가 권위.
