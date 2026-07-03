#!/bin/bash
input=$(cat)

command=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

if [ -z "$command" ]; then
  exit 0
fi

# git push 계열 차단
if echo "$command" | grep -qE '\bgit\b[^|;&]*\bpush\b'; then
  echo "위험한 명령이 감지되었습니다: git push. CLAUDE.md 지침에 따라 push는 사전 확인이 필요합니다. 사용자에게 직접 확인을 요청하세요." >&2
  exit 2
fi

# rm 계열 차단 (파일/디렉터리 삭제)
if echo "$command" | grep -qE '\brm\b'; then
  echo "위험한 명령이 감지되었습니다: rm. CLAUDE.md 지침에 따라 파일 삭제는 사전 확인이 필요합니다. 사용자에게 직접 확인을 요청하세요." >&2
  exit 2
fi

exit 0
