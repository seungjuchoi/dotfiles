#!/usr/bin/env bash
# aven TUI 커스텀 명령 (z / ㅋ). 선택한 task로 agent 탭을 연다. herdr와 Rex에서 동작한다.
# herdr prefix+o(main-tab.sh --ai), Rex ctrl+t o(main_ai_tab)처럼 라벨이 tz인
# 워크스페이스(Rex는 세션)에 tz 폴더로 새 탭을 만들고
# MAIN_AI_CMD(기본 kr)를 띄운 뒤, task 제목·설명을 프롬프트에 써 둔다. Enter는 치지 않는다.
# 마지막에 빈 줄을 하나 두고 그 아래에 커서가 오게 해서 이어서 적을 수 있게 한다.
set -euo pipefail
PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# Rex 안에서 herdr를 띄우면 둘 다 잡히므로 안쪽인 herdr를 먼저 본다.
if [ "${HERDR_ENV:-}" = 1 ]; then
    mux=herdr
elif [ -n "${REX_BLOCK:-}" ]; then
    mux=rex
else
    echo "herdr나 Rex 안에서 연 aven에서만 동작합니다" >&2
    exit 1
fi
H="${HERDR_BIN_PATH:-herdr}"

input=$(mktemp)
trap 'rm -f "$input"' EXIT
cat > "$input"

ref=$(jq -r '.selection.primary.ref // empty' "$input")
[ -n "$ref" ] || { echo "선택한 task가 없습니다" >&2; exit 1; }

# 제목·설명에서 제어 문자를 지운다. CR은 Enter로 처리돼 프롬프트가 제출될 수 있다.
clean() { tr '\t' ' ' | tr -d '\000-\011\013-\037\177'; }
title=$(jq -r '.selection.primary.task.title // ""' "$input" | clean)
desc=$(jq -r '.selection.primary.task.description // ""' "$input" | clean)

text="[$ref] $title"
[ -n "$desc" ] && text+=$'\n\n'"$desc"
text+=$'\n\n'

ai=${MAIN_AI_CMD:-$(fish -c 'echo $MAIN_AI_CMD' 2>/dev/null || true)}
ai=${ai:-kr}
dir=$(zoxide query tz 2>/dev/null) || dir=
[ -d "$dir" ] || dir=${HERDR_ACTIVE_PANE_CWD:-$HOME}
[ -d "$dir" ] || dir=$HOME

if [ "$mux" = rex ]; then
    R="${REX_BIN_DIR:+$REX_BIN_DIR/}rex"
    layout=$(jq -nc --arg cwd "$dir" --arg cmd "$ai"$'\n' \
        '{block: {flavor: "com.superlogical.terminal.shell", options: {cwd: $cwd, initial_input: $cmd}}}')
    sid=$("$R" ls --json | jq -r '[.sessions[] | select(.label == "tz")][0].session_id // empty')
    if [ -n "$sid" ]; then
        win=$("$R" api call session.new_window \
            "$(jq -nc --arg s "$sid" --argjson l "$layout" '{session_id: $s, layout: $l, focus: true}')")
    else
        win=$("$R" api call session.create \
            "$(jq -nc --argjson l "$layout" '{label: "tz", initial_windows: [{layout: $l}]}')" |
            jq -c '{session_id} + .initial_windows[0]')
        sid=$(jq -r '.session_id' <<<"$win")
    fi
    wid=$(jq -r '.window_id' <<<"$win")
    block=$(jq -r '.block_ids[0]' <<<"$win")
    # 앱 화면을 새 탭으로 넘긴다. rex do session.select는 Remote Control이 꺼져 있으면 거부돼 링크를 쓴다.
    [ ! -x /usr/bin/open ] || /usr/bin/open "rex://session/$sid?window_id=$wid" || true

    # 셸이 아닌 프로그램이 붙여넣기를 받는 상태이고 화면이 1초쯤 그대로면 준비된 것으로 본다 (최대 45초).
    ready= prev= same=0
    for _ in $(seq 90); do
        sleep 0.5
        # 탭이 닫혔거나 조회가 안 되면 기다리지 않고 바로 끝낸다.
        proc=$("$R" block call -s "$sid" -b "$block" process) || exit 1
        fg=$(jq -r '.foreground.name // empty' <<<"$proc")
        paste=$("$R" block call -s "$sid" -b "$block" modes | jq -r '.modes[] | select(.number == 2004) | .set') || paste=
        screen=$("$R" capture -s "$sid" -b "$block" --trim) || screen=
        case "$fg" in ''|login|fish|bash|zsh|sh) same=0; continue ;; esac
        if [ "$paste" = true ] && [ -n "$screen" ] && [ "$screen" = "$prev" ]; then
            same=$((same + 1))
        else
            same=0
        fi
        prev=$screen
        [ "$same" -lt 2 ] || { ready=1; break; }
    done
    [ -n "$ready" ] || { echo "agent가 45초 안에 준비되지 않았습니다 ($block)" >&2; exit 1; }

    # herdr send-text처럼 그대로 보낸다. 붙여넣기로 감싸면 Claude가 "[Pasted text]"로 접어 내용이 안 보인다.
    printf '%s' "$text" | "$R" send -s "$sid" -b "$block"
    exit 0
fi

# main-tab.sh와 같은 규칙: 라벨이 tz인 워크스페이스에 탭을 만들고, 없으면 워크스페이스를 만든다.
ws=$("$H" workspace list | jq -r '[.result.workspaces[] | select(.label == "tz")][0].workspace_id // empty')
if [ -n "$ws" ]; then
    pane=$("$H" tab create --workspace "$ws" --cwd "$dir" --focus | jq -r '.result.root_pane.pane_id')
    "$H" workspace focus "$ws" >/dev/null
else
    pane=$("$H" workspace create --cwd "$dir" --label tz --focus | jq -r '.result.root_pane.pane_id // .result.pane.pane_id')
fi
"$H" pane run "$pane" "$ai" >/dev/null

# agent가 감지되고 입력을 받을 수 있을 때까지 기다린다 (최대 45초).
ready=
for _ in $(seq 90); do
    state=$("$H" agent get "$pane" 2>/dev/null | jq -r '.result.agent.agent_status // empty') || state=
    case "$state" in idle|done) ready=1; break ;; esac
    sleep 0.5
done
[ -n "$ready" ] || { echo "agent가 45초 안에 준비되지 않았습니다 ($pane)" >&2; exit 1; }
sleep 0.5

"$H" pane send-text "$pane" "$text" >/dev/null
"$H" agent focus "$pane" >/dev/null 2>&1 || true
