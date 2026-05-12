---
name: 상수 선언 규칙
description: UI 레이아웃 등 반복 사용 매직 넘버는 private const/static readonly로 선언 후 참조
type: feedback
---
반복 사용되는 매직 넘버(`-90f`, `360f`, `18f`, `new Vector2(0.5f, 0.5f)` 등)는 인라인 사용 금지.

**Why:** 사용자가 `/btw 상수는 선언해서 사용해` 피드백. 가독성·유지보수성 향상.

**How to apply:** MonoBehaviour 클래스 상단에 `private const float Xxx = ...` 또는 `private static readonly Vector2 Xxx = ...` 선언 후 코드에서 참조. SerializeField 기본값은 해당 없음.
