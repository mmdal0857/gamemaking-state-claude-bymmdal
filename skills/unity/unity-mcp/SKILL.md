---
name: unity-mcp
description: Use when querying Unity Editor state via MCP — scene hierarchy, console logs, test runner, menu execution, component inspection. Requires Unity Editor to be open.
---

# Unity MCP 도구 가이드

Unity Editor가 열려 있을 때 WebSocket(포트 8090)으로 실시간 양방향 접근.
프로젝트: `<your-unity-project-root>`

## Editor 상태 판단 — CLI vs MCP 선택

```
Editor 닫힘  →  unity-cli 스킬 사용 (batchmode, 항상 동작)
Editor 열림  →  이 스킬 (MCP, 실시간)
불확실       →  get_console_logs(limit:1) 시도 → 실패 시 unity-cli fallback
```

## 토큰 절약 필수 파라미터

| 도구 | 필수 설정 | 이유 |
|------|-----------|------|
| `get_console_logs` | `includeStackTrace: false` | 토큰 80-90% 절약 |
| `get_console_logs` | `logType: "error"` | 에러만 필터 |
| `get_console_logs` | `limit: 20` | 기본값 50, 필요한 만큼만 |

## 주요 도구 패턴

### 씬 Hierarchy 조회
```
mcp__mcp-unity__get_scene_info
→ 현재 씬 이름, 루트 오브젝트 목록, dirty 상태
```

### 특정 GameObject 상세 조회
```
mcp__mcp-unity__get_gameobject { "name": "TooltipManager" }
→ 컴포넌트 목록, SerializeField 값
```

### 콘솔 에러 확인 (코드 수정 후)
```
mcp__mcp-unity__get_console_logs {
  "logType": "error",
  "includeStackTrace": false,
  "limit": 20
}
```

### 스크립트 재컴파일 후 에러 확인
```
1. mcp__mcp-unity__recompile_scripts
2. mcp__mcp-unity__get_console_logs { logType: "error", includeStackTrace: false }
```

### CardDbSeeder 실행 (Editor 열림 시 CLI보다 빠름)
```
mcp__mcp-unity__execute_menu_item {
  "menuPath": "Tools/<YourProject>/Build Card Database"
}
```

### 테스트 실행
```
mcp__mcp-unity__run_tests { "testMode": "EditMode" }
→ CardDbSeederTests 12개 + VerticalSliceTests 3개 = 15개 포함
```

### 컴포넌트 값 변경 (런타임 디버깅)
```
mcp__mcp-unity__update_component {
  "gameObjectName": "TooltipPanel",
  "componentName": "TooltipPanel",
  "fields": { "fieldName": value }
}
```

### GameScene 필수 오브젝트 확인
```
mcp__mcp-unity__get_scene_info
→ Root Count 확인 후 get_gameobject로 개별 매니저 존재 확인
  필수: GameManager, UIManager, CardFactory, CardEffectRegistry, TooltipManager
```

## batch_execute 패턴

단일 요청으로 여러 작업 묶음 실행. 네트워크 왕복 최소화.

**지원 도구:** `get_scene_info`, `get_gameobject`, `execute_menu_item`, `update_component`, `move_gameobject` 등 대부분의 액션 도구
**미지원:** `get_console_logs`, `run_tests` (Unknown tool 에러)

### 패턴 1: DB 시딩 + 씬 상태 확인
```
mcp__mcp-unity__batch_execute {
  "operations": [
    { "id": "seed", "tool": "execute_menu_item",
      "params": { "menuPath": "Tools/<YourProject>/Build Card Database" } },
    { "id": "scene", "tool": "get_scene_info" }
  ],
  "stopOnError": false
}
```

### 패턴 2: GameScene 매니저 일괄 감사
```
mcp__mcp-unity__batch_execute {
  "operations": [
    { "id": "scene",   "tool": "get_scene_info" },
    { "id": "gm",      "tool": "get_gameobject", "params": { "idOrName": "GameManager" } },
    { "id": "ui",      "tool": "get_gameobject", "params": { "idOrName": "UIManager" } },
    { "id": "factory", "tool": "get_gameobject", "params": { "idOrName": "CardFactory" } },
    { "id": "effects", "tool": "get_gameobject", "params": { "idOrName": "CardEffectRegistry" } },
    { "id": "tooltip", "tool": "get_gameobject", "params": { "idOrName": "TooltipManager" } }
  ],
  "stopOnError": false
}
```

### 패턴 3: 컴포넌트 값 변경 + 씬 저장 (atomic)
```
mcp__mcp-unity__batch_execute {
  "atomic": true,
  "operations": [
    { "id": "update", "tool": "update_component",
      "params": { "gameObjectName": "...", "componentName": "...", "fields": { ... } } },
    { "id": "save",   "tool": "save_scene" }
  ]
}
```
`atomic: true` → 실패 시 Unity Undo 시스템으로 전체 롤백

## 주의사항

- Editor 재컴파일 중 MCP 응답 지연 가능 → 완료 대기 후 재시도
- `update_component`는 런타임 상태만 변경 — 씬 파일에 영구 저장하려면 `save_scene` 추가 호출 필요
- WebSocket 연결 실패 시 Unity Editor에서 `Window > MCP Unity` 패널 확인

## ⚠️ 알려진 타입 오류 / 동작 제한

### 파라미터 타입 — 반드시 JSON 네이티브 타입 사용

| 도구 | 파라미터 | 올바른 타입 | 잘못된 예 |
|------|----------|-------------|-----------|
| `batch_execute` | `operations` | JSON array | `"[...]"` (문자열) |
| `batch_execute` | `stopOnError` | boolean | `"false"` |
| `get_console_logs` | `limit` | integer | `"20"` |
| `get_console_logs` | `includeStackTrace` | boolean | `"false"` |

### get_gameobject — 비활성 GO 탐색 불가
`SetActive(false)` 상태인 오브젝트는 이름으로 찾을 수 없음.
→ 씬 YAML `grep`으로 확인하거나, 활성화 후 조회.

### 신규 Editor 스크립트 MenuItem 인식 지연
`recompile_scripts`만으로는 메뉴에 나타나지 않을 수 있음.
→ `execute_menu_item("Assets/Refresh")` 호출 후 `recompile_scripts` 재실행.

## MCP 서버 재빌드

Unity Editor가 자동으로 빌드. 실패 시(PATH 이슈 등) Git Bash에서 수동 실행:

```bash
cd "f:/Project/Test/TestProject/mcp-server"
npm install && npm run build
# → build/index.js 생성 확인
```

등록 경로: `.mcp.json` → `<your-unity-project-root>/mcp-server/build/index.js`
