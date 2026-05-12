---
name: reference_gemini_collab_skill
description: gemini-collab 스킬 위치, 워크플로우, 파일 컨벤션 (A/B/C 3가지 패턴)
type: reference
---

`~/.claude/skills/gemini-collab/SKILL.md`

- **Workflow A**: Claude가 `collab/gemini_task.md` 작성 → 사용자가 Gemini에 전달 → Gemini가 `collab/YYYY-MM-DD-<topic>.md` 출력 → Claude가 CLAUDE.md 대조 후 구현
- **Workflow B**: Claude 구현 완료 → Gemini 외부 리뷰 리포트 생성 → Claude 반영 여부 결정 (사용자가 리포트 가져오면 검토)
- **Workflow C**: Gemini가 C# 뼈대(skeleton) 스크립트를 먼저 작성 → 사용자가 Claude에게 전달 → Claude가 CLAUDE.md 아키텍처 대조 후 완성 구현 (2026-03-27 Enemy AI 시스템에서 처음 적용)
- `collab/` 폴더: 프로젝트 루트, `.gitignore` 등록됨 (임시 분석 파일)
- `evaluation_report.md`: 프로젝트 루트, `.gitignore` 등록됨
