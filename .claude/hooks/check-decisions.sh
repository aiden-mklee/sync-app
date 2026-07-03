#!/bin/bash
input=$(cat)

# 무한 루프 방지: 이미 이 훅 때문에 계속된 경우 통과
if echo "$input" | jq -e '.stop_hook_active == true' > /dev/null 2>&1; then
  exit 0
fi

changed=$(git status --porcelain 2>/dev/null)

# src/ 변경이 있는데 DECISIONS.md 변경이 없으면 차단
if echo "$changed" | grep -qE '^\s*[AM?].*src/' && \
   ! echo "$changed" | grep -q 'DECISIONS.md'; then
  echo "src/ 변경이 있지만 DECISIONS.md에 기록이 없습니다. CLAUDE.md의 템플릿으로 이번 작업의 결정 사항을 기록한 뒤 종료하세요. UI 변경이 있었다면 npm run snap도 실행하세요." >&2
  exit 2
fi

exit 0
