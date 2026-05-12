---
name: reference_unity_debug_logging_skill
description: unity-debug-logging 스킬 위치 및 포함 패턴
type: reference
---

`~/.claude/skills/unity-debug-logging/SKILL.md`

Unity C# 스크립트 작성·리뷰 시 자동 트리거. 포함 내용:
- SerializeField 검증 (`Awake()` null 체크, `nameof()`, `this`)
- Singleton 상속 클래스의 `protected override Awake()` + `base.Awake()` 패턴
- 메서드 파라미터 가드 (MonoBehaviour: `this` 포함, 일반 클래스: 제외)
- Exception 로깅: `Debug.LogException(e, this)` 권장 / `e.ToString()` 인라인 대안
- Singleton.Instance 루프 내 반복 접근 금지 → 루프 전 로컬 캐싱
