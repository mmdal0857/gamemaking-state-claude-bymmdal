---
name: gemma-collab 스킬 참조
description: gemma-collab 스킬 위치, 워크플로우 구조, 헬퍼 스크립트 경로
type: reference
---

`~/.claude/skills/gemma-collab/SKILL.md`

## 워크플로우
- **Workflow Q**: Claude 구현 완료 → Gemma 코드 리뷰 (무료·로컬)
- **Workflow G**: Claude 스펙 설계 → Gemma 보일러플레이트 생성 → Claude 적용
- **Workflow L**: ko 원본 → Gemma 번역 (JSON 반환) → Claude DB 삽입
- **Workflow S**: 긴 문서 → Gemma 요약 → Claude 컨텍스트 절약

## 헬퍼 스크립트
- `scripts/gemma.py` — Ollama 8B (~31 tok/s, CPU)
- `scripts/gemma_lm.py` — LM Studio 26B (~25 tok/s, GPU Vulkan) ← 추천

```bash
python3 scripts/gemma.py "<프롬프트>"
python3 scripts/gemma_lm.py "<프롬프트>"
cat <file> | python3 scripts/gemma_lm.py -
--system "<시스템 프롬프트>"
```

## 모델 구성 (RX 9070 XT 실측)
- Ollama `gemma4:latest` (8B): ~31 tok/s, CPU 폴백 (RDNA 4 Ollama 미지원)
- LM Studio `google/gemma-4-26b-a4b` (26B): ~25 tok/s, GPU Vulkan ← 추천
- LM Studio 서버: `http://127.0.0.1:1234` (ROCm Vulkan 런타임 설치 필요)

## Gemini/Codex와 차이
- Gemma: 로컬 완전 무료, Bash 동기 호출, stdout만 반환, 민감 코드 안전
- Gemini: 대용량 컨텍스트, 수동 파일 전달
- Codex: 레포 파일 직접 수정, CLI 자동 호출
