---
name: feedback_important_plans_model
description: 중요한 구현 플랜 실행 시 Claude Opus 4.6 사용 지침
type: feedback
---

중요한 구현 플랜을 실행할 때는 반드시 **최신 Claude Opus** 모델을 사용한다. 특정 버전 고정 금지 — 버전 이슈 방지를 위해 항상 최신 Opus 사용.

**Why:** 사용자가 중요 작업에 최고 성능 모델을 요청. 특정 버전(`claude-opus-4-6` 등) 고정 시 추후 버전 이슈 발생 가능성 있음.

**How to apply:**
- subagent-driven-development 또는 executing-plans 스킬 사용 시 `model: opus` 파라미터 지정
- 플랜 헤더에 "최신 Claude Opus" 명시 (버전 번호 고정 금지)
- 단순 탐색·리서치·문서 작업은 기본 모델 사용 가능, 코드 구현 단계부터 Opus 적용
