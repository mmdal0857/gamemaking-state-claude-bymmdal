---
name: Anthropic Adviser Tool 패턴
description: Anthropic API adviser-tool-2026-03-01 베타 — Sonnet 실행 + Opus 어드바이저 패턴 및 적용 위치
type: reference
---
## Adviser Tool (beta: advisor-tool-2026-03-01)

Sonnet이 대부분 생성, 복잡한 판단만 Opus에 위임 → ~12% 비용 절감.

### 사용 패턴 (Node.js SDK)
```js
const response = await client.beta.messages.create({
    betas: ['advisor-tool-2026-03-01'],
    model: 'claude-sonnet-4-6',        // 실행 모델
    max_tokens: 8192,
    tools: [{
        type: 'advisor_20260301',
        name: 'advisor',
        model: 'claude-opus-4-6',      // 어드바이저
    }],
    messages: [{ role: 'user', content: prompt }],
});
```

### 적용된 위치
- `scripts/generate-card-frames.js` — `--claude` 모드 SVG 생성에 적용 (2026-04-10)

### 주의사항
- 현재 베타 — Anthropic 계정 팀 액세스 승인 필요 (403 발생 시 확인)
- Claude Code settings.json에서 전역 설정 불가 — 스크립트 코드 레벨에서만 적용
