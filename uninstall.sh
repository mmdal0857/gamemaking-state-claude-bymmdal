#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="${HOME}/.claude/skills"

echo ""
echo "심링크로 설치된 스킬을 제거합니다."
echo ""

removed=0
for skill_dir in "${REPO_DIR}/skills"/*/*/; do
  skill_name="$(basename "$skill_dir")"
  link_target="${SKILLS_DIR}/${skill_name}"

  if [ -L "$link_target" ]; then
    real_target="$(readlink "$link_target")"
    if [[ "$real_target" == "${REPO_DIR}"* ]]; then
      rm "$link_target"
      echo "  제거됨: ${skill_name}"
      ((removed++))
    fi
  fi
done

if [ "$removed" -eq 0 ]; then
  echo "  제거할 심링크 없음."
fi

echo ""
echo "완료. memory/ 복사본은 수동으로 삭제하세요."
echo ""
