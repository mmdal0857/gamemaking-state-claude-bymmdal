#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CLAUDE_DIR="${HOME}/.claude"
SKILLS_DIR="${CLAUDE_DIR}/skills"

# 색상
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "gamemaking-state-claude-bymmdal installer"
echo "=========================================="
echo ""
echo "설치할 카테고리를 선택하세요:"
echo "  [1] core      — 범용 스킬 + 메모리 (추천)"
echo "  [2] unity     — Unity 스킬 + 규칙 + 메모리"
echo "  [3] local-ai  — Gemma/Gemini 협업 (Ollama/LM Studio 필요)"
echo "  [all]         — 전체 설치"
echo ""
read -rp "선택 (1/2/3/all): " choice

install_skills() {
  local category="$1"
  local src="${REPO_DIR}/skills/${category}"

  if [ ! -d "$src" ]; then
    echo "  스킬 폴더 없음: $src"
    return
  fi

  mkdir -p "$SKILLS_DIR"

  for skill_dir in "$src"/*/; do
    local skill_name
    skill_name="$(basename "$skill_dir")"
    local link_target="${SKILLS_DIR}/${skill_name}"

    if [ -L "$link_target" ]; then
      echo -e "  ${YELLOW}이미 있음${NC}: ${skill_name} (심링크 유지)"
    elif [ -d "$link_target" ]; then
      echo -e "  ${YELLOW}건너뜀${NC}: ${skill_name} (기존 폴더 존재, 수동 처리 필요)"
    else
      ln -s "$skill_dir" "$link_target"
      echo -e "  ${GREEN}✓${NC} ${skill_name}"
    fi
  done
}

copy_memory() {
  local category="$1"
  local src="${REPO_DIR}/memory/${category}"

  if [ ! -d "$src" ] || [ -z "$(ls -A "$src" 2>/dev/null)" ]; then
    return
  fi

  echo ""
  echo "  memory/${category}/ 파일을 복사할 경로를 입력하세요."
  echo "  (비워두면 건너뜀)"
  echo "  예: /c/Users/<you>/.claude/projects/<project-hash>/memory"
  read -rp "  경로: " mem_dest

  if [ -z "$mem_dest" ]; then
    echo "  건너뜀"
    return
  fi

  mkdir -p "$mem_dest"
  for f in "$src"/*.md; do
    [ -f "$f" ] || continue
    local fname
    fname="$(basename "$f")"
    if [ -f "${mem_dest}/${fname}" ]; then
      echo -e "  ${YELLOW}건너뜀${NC}: ${fname} (이미 존재)"
    else
      cp "$f" "${mem_dest}/${fname}"
      echo -e "  ${GREEN}✓${NC} ${fname}"
    fi
  done
}

announce_rules() {
  local category="$1"
  local src="${REPO_DIR}/rules/${category}"

  if [ ! -d "$src" ] || [ -z "$(ls -A "$src" 2>/dev/null)" ]; then
    return
  fi

  echo ""
  echo "  rules/${category}/ — CLAUDE.md에 다음 줄을 추가하세요:"
  for f in "$src"/*.md; do
    [ -f "$f" ] || continue
    echo "    @${REPO_DIR}/rules/${category}/$(basename "$f")"
  done
}

run_category() {
  local cat="$1"
  echo ""
  echo "[ ${cat} ]"
  install_skills "$cat"
  copy_memory "$cat"
  announce_rules "$cat"
}

case "$choice" in
  1) run_category "core" ;;
  2) run_category "unity" ;;
  3) run_category "local-ai" ;;
  all)
    run_category "core"
    run_category "unity"
    run_category "local-ai"
    ;;
  *)
    echo "잘못된 선택: $choice"
    exit 1
    ;;
esac

echo ""
echo "설치 완료."
echo "스킬 업데이트: 이 저장소에서 git pull 하면 자동 반영됩니다."
echo ""
