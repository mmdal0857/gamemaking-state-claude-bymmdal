---
name: gemma-collab
description: Use when user says "겜마랑 같이", "gemma-collab", or wants to run a local AI task (code review, translation, generation) with zero API cost and no data leaving the machine.
---

# Gemma Collaboration (Local AI)

Gemma4는 로컬 구동되는 완전 무료 AI다. **Ollama**(8B 경량)와 **LM Studio**(26B 고품질, AMD GPU 가속) 두 백엔드를 상황에 따라 선택한다. Claude가 CLAUDE.md 규칙을 수호하고 프롬프트를 설계하면, Gemma4는 Bash stdout으로 결과를 반환한다. 파일을 직접 수정하지 않는다 — 출력을 Claude가 검토 후 적용한다.

**다른 협업 도구와의 핵심 차이:**

| 항목 | Gemma4 (로컬) | Gemini (클라우드) | Codex (클라우드) |
|------|--------------|-----------------|----------------|
| 비용 | **무료** | API 과금 | API 과금 |
| 프라이버시 | **로컬 완전 격리** | 클라우드 전송 | 클라우드 전송 |
| 호출 방식 | **Bash 동기** | 수동 파일 전달 | CLI 자동 호출 |
| 파일 수정 | 없음 (stdout만) | 없음 | 직접 수정 가능 |
| 컨텍스트 | 소~중 (파일 일부) | 대용량 전체 | 레포 전체 |

## 모델 선택 (실측 벤치마크, RX 9070 XT 16GB)

| 모델 | 백엔드 | 속도 | 용도 |
|------|--------|------|------|
| `gemma4:latest` (8B) | Ollama | ~31 tok/s (CPU, RDNA4 미지원) | 빠른 단순 작업 |
| `google/gemma-4-26b-a4b` (26B) | LM Studio | **~25 tok/s (GPU Vulkan)** | 고품질 코드리뷰·번역·생성 — **추천** |

> Ollama는 RDNA 4(gfx1201) GPU 미지원으로 CPU 폴백. LM Studio + ROCm Vulkan으로 26B GPU 가속.

## 호출 방법

```bash
# Ollama 8B (빠른 단순 작업)
python3 scripts/gemma.py "<프롬프트>"
cat <file> | python3 scripts/gemma.py -
python3 scripts/gemma.py "<프롬프트>" --system "<시스템 프롬프트>"

# LM Studio 26B (고품질, LM Studio 서버 켜져 있어야 함)
python3 scripts/gemma_lm.py "<프롬프트>"
cat <file> | python3 scripts/gemma_lm.py -
```

**헬퍼**: `scripts/gemma.py` (Ollama) / `scripts/gemma_lm.py` (LM Studio `http://127.0.0.1:1234`)

---

## Workflows

### Workflow Q — 코드 리뷰 (Claude 구현 → Gemma 2nd Opinion)
> 언제: 구현 완료 후 비용 없이 외부 시각이 필요할 때, 민감한 코드를 클라우드에 올리기 꺼릴 때

```bash
cat Assets/Scripts/Core/GameManager.cs | python3 scripts/gemma_lm.py - \
  --system "Unity C# 코드 리뷰어. ?? 연산자 금지, FindObjectOfType 금지 규칙으로 버그와 품질 지적."
```

### Workflow G — 생성 위임 (Claude 스펙 → Gemma 보일러플레이트)
> 언제: 반복 패턴 스켈레톤, 주석, 문서 초안 등 노동 집약적 텍스트 생성

```bash
python3 scripts/gemma_lm.py \
  "Unity C# ICardEffect 구현 스켈레톤: HealEffect, value로 HP 회복. ?? 연산자 금지." \
  --system "Unity C# 전문가. 코드만 출력."
```

### Workflow L — 번역 (ko 원본 → 영어, 로컬 격리)
> 언제: DB 게임 텍스트를 번역할 때. 민감한 텍스트를 클라우드에 올리기 꺼릴 때

```bash
python3 scripts/gemma_lm.py \
  '한국어→영어 번역. JSON 배열만: [{"ko":"원문","en":"번역"}]\n공격: 피해를 줍니다\n방어: 피해를 막습니다' \
  --system "게임 텍스트 번역가. JSON만 출력."
```

### Workflow S — 요약 (긴 문서 → Claude 컨텍스트 절약)

```bash
cat docs/superpowers/specs/2026-03-19-vertical-slice-design.md | python3 scripts/gemma.py - \
  --system "핵심 아키텍처 결정사항만 불릿으로 요약. 500자 이내."
```

---

## 프로젝트 컨텍스트 주입

Gemma에게 프로젝트 규칙을 학습시키려면 `docs/gemma-context.md`를 stdin으로 전달:

```bash
# 컨텍스트 + 질문
cat docs/gemma-context.md | python3 scripts/gemma_lm.py \
  "위 컨텍스트 기반으로 다음 코드를 리뷰해줘:\n<코드>" \
  --system "Unity C# 코드 리뷰어. 규칙 위반만 불릿으로."

# 컨텍스트 + 파일
(cat docs/gemma-context.md; echo "---"; cat Assets/Scripts/Core/BattleManager.cs) \
  | python3 scripts/gemma_lm.py - --system "Unity C# 코드 리뷰어."
```

**컨텍스트 문서**: `docs/gemma-context.md` (프로젝트 규칙·패턴 요약)

---

## 이 프로젝트 전용 시스템 프롬프트

Workflow Q/G에 항상 포함:
```
Unity C# 프로젝트 규칙:
- ?? 연산자 금지 → 명시적 == null 사용
- FindObjectOfType 금지 → FindFirstObjectByType<T>() 사용
- GameScene 전용 매니저에 Singleton<T> 사용 금지
- OnDestroy에서 Instance 직접 참조 금지
- 이모지 사용 금지
```

---

## 언제 Gemma vs Gemini vs Codex?

| 상황 | 도구 |
|------|------|
| 민감한 코드, 클라우드 전송 불가 | **Gemma Q** |
| 비용 없는 빠른 2nd opinion | **Gemma Q** |
| 보일러플레이트·스켈레톤 초안 | **Gemma G** |
| 게임 텍스트 번역 (로컬) | **Gemma L** |
| 전체 코드베이스 대용량 분석 | **Gemini Workflow A** |
| 레포 파일 직접 자동 수정 | **Codex Workflow T** |
| 구현 완료 후 git diff 리뷰 | **Codex Workflow R** |

## 주의사항

- Gemma 출력에 CLAUDE.md 규칙 위반 항목이 있으면 Claude가 명시적으로 플래그 후 보완한다.
- **컨텍스트 제한**: 긴 파일은 핵심 섹션만 발췌. 전체 코드베이스 분석은 Gemini Workflow A 사용.
- **LM Studio 미실행 시**: `scripts/gemma_lm.py` 연결 실패 → LM Studio 실행 후 Local Server 시작.
- `collab/` 폴더는 `.gitignore` 등록 — 임시 출력 파일이 커밋에 포함되지 않도록 관리.
