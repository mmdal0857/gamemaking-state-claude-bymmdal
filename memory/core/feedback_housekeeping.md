---
name: "'정리해줘' = housekeeping"
description: 사용자가 "정리해줘"라고 말하면 요약이 아니라 housekeeping(working tree 정리·커밋·잔존 파일 처리)을 의미
type: feedback
---
"정리해줘" = **housekeeping**. 요약(summary) 아님.

**Why:** 2026-04-11 M1 Vertical Slice 완료 후 사용자가 "정리해줘"라고 했을 때 단순 요약 리포트를 출력했으나, 사용자 의도는 working tree 정리(staged/untracked 파일 처리·누락 meta 커밋·stash 등)였음.

**How to apply:**
- "정리해줘" / "정리하자" / "정리 좀" 등 들리면 즉시 working tree 상태 점검(`git status`) 후 실제 정리 작업 수행
- 현재 작업과 관련된 미커밋/untracked 파일부터 먼저 확인 (예: 누락된 `.meta`, 해당 기능 관련 파일)
- 관련 없는 잔존 파일은 리스트로 보여주고 사용자 결정(commit/stash/무시) 물어봐도 됨
- 요약이 필요하면 명시적으로 "요약해줘" / "정리해서 알려줘" / "리포트" 같은 표현 사용
