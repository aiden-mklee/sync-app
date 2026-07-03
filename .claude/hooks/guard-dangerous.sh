#!/bin/bash
input=$(cat)

command=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)

if [ -z "$command" ]; then
  exit 0
fi

# 백슬래시 줄이음(\<개행>)만 한 줄로 합친다. grep은 줄 단위로 검사하므로
# "git \" 다음 줄에 "push ..."처럼 셸 라인 연속으로 쪼갠 명령은 실제로는 한
# 문장으로 실행되는데도 원래는 검사를 우회했다. 반면 heredoc 본문 등 서로
# 무관한 줄까지 합치면 커밋 메시지에 "push" 단어만 있어도 오탐이 나므로
# 다른 개행은 그대로 줄 단위로 둔다.
normalized=$(printf '%s' "$command" | awk '{ if (sub(/\\$/, "")) { buf = buf $0 " " } else { print buf $0; buf = "" } } END { if (buf != "") print buf }')

# git push 계열 차단
if echo "$normalized" | grep -qiE '\bgit\b[^|;&]*\bpush\b'; then
  echo "위험한 명령이 감지되었습니다: git push. CLAUDE.md 지침에 따라 push는 사전 확인이 필요합니다. 사용자에게 직접 확인을 요청하세요." >&2
  exit 2
fi

# rm 계열 차단 (파일/디렉터리 삭제)
if echo "$normalized" | grep -qiE '\brm\b'; then
  echo "위험한 명령이 감지되었습니다: rm. CLAUDE.md 지침에 따라 파일 삭제는 사전 확인이 필요합니다. 사용자에게 직접 확인을 요청하세요." >&2
  exit 2
fi

exit 0
