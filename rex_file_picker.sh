#!/usr/bin/env bash
# ctrl+t e 팝업에서 호출 — fzf 로 파일을 골라 경로를 원래 pane 커서에 넣는다.
# herdr_file_picker.sh 를 rex 로 옮긴 것. REX_TARGET_BLOCK 은 init.lua 의 file_picker 액션이 넘긴다.
# Tab 다중선택. git 저장소 안이면 루트 기준 상대경로, 아니면 현재 폴더 기준.
# 원래 pane 의 전면 프로그램이 셸이 아니면(claude·kiro·pi 등) @경로, 셸이면 이스케이프한 경로.
set -euo pipefail
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"
target=${REX_TARGET_BLOCK:?}
base=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
cd "$base"

selected=$(fd --type f --hidden --exclude .git | fzf -m --reverse \
    --preview 'bat --color=always --style=numbers --line-range=:200 {}') || exit 0
[ -n "$selected" ] || exit 0

fg=$(rex do -b "$target" com.superlogical.terminal.process --json 2>/dev/null | jq -r '.foreground.name // empty')
case "$fg" in fish|zsh|bash|sh|-fish|-zsh|-bash|"") agent= ;; *) agent=1 ;; esac
out=
while IFS= read -r f; do
    if [ -n "$agent" ]; then out+="@$f "; else printf -v q '%q' "$f"; out+="$q "; fi
done <<< "$selected"
rex send -b "$target" "$out"
