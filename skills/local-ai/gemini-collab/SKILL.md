---
name: gemini-collab
description: Structures collaboration between Gemini (large-scale contextual analysis & implementation) and Claude (rules enforcement + architecture). Use when user says "제미나이랑 같이", "gemini-collab", or wants cross-AI collaboration.
---

# Gemini Collaboration

Gemini has a massive context window and powerful file manipulation/editing capabilities. Claude enforces project rules (`CLAUDE.md`), plans the architecture, and handles high-level project management. This skill formalizes their synergistic handoff.

## Workflows

### Workflow A — Gemini 분석 (분석/리뷰 → Claude 구현)
> 언제: 소스 전체 분석, 아키텍처 파악, 리팩토링 계획 등 대규모 컨텍스트 읽기가 필요할 때
1. **Claude: `collab/gemini_task.md` 작성** (분석 요청)
2. **User: 제미나이에게 파일 전달** → 분석 지시
3. **Gemini: `collab/YYYY-MM-DD-<topic>.md` 출력** (분석 및 가이드 문서)
4. **Claude: 결과물 읽기** → `CLAUDE.md` 규칙 대조 후 실제 구현 진행

### Workflow B — Claude 선행 구현 (Claude 구현 → Gemini 검증)
> 언제: 대규모 핵심 아키텍처 구현 완료 후 엣지 케이스 및 버그에 대한 외부 시각 검증
1. **Claude: 구현 완료** 후 `collab/gemini_task.md` 작성 (검토 요청 포인트 명시)
2. **User: 제미나이에게 검토 지시**
3. **Gemini: `collab/YYYY-MM-DD-<topic>.md` 출력** (코드 레벨 리뷰, 치명적 버그 식별)
4. **Claude: 피드백 검토** 및 수정 사항 반영

### Workflow C — Gemini 선행 구현 (Claude 설계 → Gemini 대량 구현) ⭐ (추가됨)
> 언제: 단순 반복되는 보일러플레이트, 대량의 스크립트 리팩토링, 전체 파일 일괄 수정 등 "노동 집약적" 코딩이 필요할 때
1. **Claude: `collab/gemini_task.md` 작성** (수정 범위와 구현 가이드, 규칙 명시)
2. **User: 제미나이에게 구현 지시**
3. **Gemini: 로컬 파일들 직접 수정 (편집/생성)** 후 작업 완료 보고서 생성
4. **Claude: 변경된 코드 리뷰** 및 `CLAUDE.md` 규칙 누락분 보완

---

## 템플릿: gemini_task.md

```md
# Gemini Task: <topic>
Date: YYYY-MM-DD
Workflow: A | B | C

## 목적
<한 줄 요약>

## 대상 파일 / 폴더
- <절대 경로 1>
- <절대 경로 2>

## 컨텍스트 및 제약 사항
- `CLAUDE.md`에서 지켜야 할 주요 규칙 요약 (예: "DatabaseManager 직접 참조 금지")

## 요청 사항
1. <구체적 질문, 분석 항목, 또는 구현해야 할 기능 체크리스트>
2. ...

## 출력 경로
collab/YYYY-MM-DD-<topic>.md (결과 및 수정 내역 요약용)
```

---

## 역할 분리 원칙

| 항목 | Gemini (제미나이) | Claude (클로드) |
|------|--------------------|-------------------|
| 강점 | 광범위한 컨텍스트 분석, 대규모 파일 동시 편집, 빠른 코드 작성 | 세밀한 아키텍처 설계, 프로젝트 룰(CLAUDE.md) 수호 및 적용 |
| 분석 | 실제 프로젝트 파일과 폴더를 폭넓게 읽고 분석 | 제한된 컨텍스트 내에서 논리적 추론 및 설계 점검 |
| 구현 | (Workflow C) 대규모 리팩토링 및 뼈대 코드 일괄 작성 | (Workflow A) 핵심 로직 및 복잡한 아키텍처 집중 구현 |
| 검증 | (Workflow B) 코드 기반 동작 검증 및 엣지 케이스 탐지 | `CLAUDE.md` 기준 코드 품질 및 일관성 검증 |

## 주의사항

- Gemini 출력에 `CLAUDE.md` 규칙 위반 항목이 있으면 Claude가 명시적으로 플래그 후 사용자에게 보고하고 보완합니다.
- Gemini가 **직접 코드를 수정한 경우 (Workflow C)**, Claude는 구현된 코드가 프로젝트 컨벤션에 맞는지 리뷰하는 역할을 주도합니다.
- `collab/` 폴더는 `.gitignore` 등록 — 임시 분석 파일이 커밋에 포함되지 않도록 관리합니다.
