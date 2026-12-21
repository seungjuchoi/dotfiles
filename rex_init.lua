-- Rex keybindings migrated from tmux, Herdr, Ghostty, WezTerm and iTerm2.
-- tmux and Herdr share the prefix ctrl+t; where both bound a key, Herdr's binding is kept.

------------------------------------------------------------------------
-- tmux (~/.tmux.conf)
------------------------------------------------------------------------
rex.bind("ctrl+t>ctrl+t", "pane.send_key", { key = "ctrl+t" })                 -- :3 send-prefix
rex.bind("ctrl+t>shift+5", "pane.split", { direction = "right" })              -- :53
rex.bind("ctrl+t>ctrl+shift+-", "pane.split", { direction = "down" })          -- :59
rex.bind("ctrl+t>ctrl+/", "pane.split", { direction = "down" })                -- :60
rex.bind("ctrl+shift+up", "pane.resize", { amount = 5, direction = "up" })     -- :161
rex.bind("ctrl+shift+down", "pane.resize", { amount = 5, direction = "down" }) -- :162
rex.bind("ctrl+shift+left", "pane.resize", { amount = 5, direction = "left" }) -- :163
rex.bind("ctrl+shift+right", "pane.resize", { amount = 5, direction = "right" }) -- :164

------------------------------------------------------------------------
-- Herdr (~/.config/herdr/config.toml)
------------------------------------------------------------------------
rex.bind("ctrl+t>s", "client.settings")
rex.bind("ctrl+t>ctrl+s", "client.settings")
rex.bind("ctrl+t>w", "session.switch")
rex.bind("ctrl+t>ctrl+w", "session.switch")
rex.bind("ctrl+,", "session.switch")
rex.bind("ctrl+t>g", "client.sidebar.activity.toggle")       -- 원래 session.switch
rex.bind("ctrl+t>ctrl+g", "client.sidebar.activity.toggle")  -- 원래 session.switch
rex.bind("ctrl+t>c", "client.tab.new")
rex.bind("ctrl+t>ctrl+c", "client.tab.new")
rex.bind("ctrl+t>[", "client.tab.previous")
rex.bind("ctrl+t>ctrl+[", "client.tab.previous")
rex.bind("ctrl+t>]", "client.tab.next")
rex.bind("ctrl+t>ctrl+]", "client.tab.next")
rex.bind("ctrl+t>ctrl+5", "client.tab.next")
rex.bind("ctrl+t>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+t>ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+t>backspace", "pane.focus", { direction = "left" })
rex.bind("ctrl+t>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+t>ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+t>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+t>ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+t>l", "pane.focus", { direction = "right" })
rex.bind("ctrl+t>ctrl+l", "pane.focus", { direction = "right" })
rex.bind("ctrl+t>v", "pane.split", { direction = "right" })
rex.bind("ctrl+t>ctrl+v", "pane.split", { direction = "right" })
rex.bind("ctrl+t>-", "pane.split", { direction = "down" })
rex.bind("ctrl+t>ctrl+-", "pane.split", { direction = "down" })
rex.bind("ctrl+t>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+t>x", "pane.close")
rex.bind("ctrl+t>ctrl+x", "pane.close")
rex.bind("ctrl+t>z", "pane.zoom")
rex.bind("ctrl+t>ctrl+z", "pane.zoom")

rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")
rex.bind("resize/escape", "client.mode.exit")
rex.bind("ctrl+t>r", "client.mode.enter", { name = "resize" })
rex.bind("ctrl+t>ctrl+r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left", "pane.resize", { direction = "left" })
rex.bind("resize/down", "pane.resize", { direction = "down" })
rex.bind("resize/up", "pane.resize", { direction = "up" })
rex.bind("resize/right", "pane.resize", { direction = "right" })

rex.bind("ctrl+t>b", "client.sidebar.toggle")
rex.bind("ctrl+t>ctrl+b", "client.sidebar.toggle")

------------------------------------------------------------------------
-- Ghostty (~/.config/ghostty/config)
------------------------------------------------------------------------
rex.bind("shift+cmd+h", "pane.focus", { direction = "left" })
rex.bind("shift+cmd+j", "pane.focus", { direction = "down" })
rex.bind("shift+cmd+k", "pane.focus", { direction = "up" })
rex.bind("shift+cmd+l", "pane.focus", { direction = "right" })

------------------------------------------------------------------------
-- WezTerm (~/.config/wezterm/wezterm.lua)
------------------------------------------------------------------------
rex.bind("cmd+backspace", "pane.send_key", { key = "ctrl+u" })                 -- :46
rex.bind("ctrl+shift+[", "client.tab.move", { direction = "backward" })        -- :55
rex.bind("ctrl+shift+]", "client.tab.move", { direction = "forward" })         -- :59

------------------------------------------------------------------------
-- iTerm2 (GlobalKeyMap)
------------------------------------------------------------------------
rex.bind("cmd+right", "pane.focus_next")                                       -- 0xf703-0x300000, action 0
rex.bind("cmd+left", "pane.focus_previous")                                    -- 0xf702-0x300000, action 2
rex.bind("shift+cmd+right", "client.tab.move", { direction = "forward" })      -- 0xf703-0x320000, action 34
rex.bind("shift+cmd+left", "client.tab.move", { direction = "backward" })      -- 0xf702-0x320000, action 33

------------------------------------------------------------------------
-- herdr [[keys.command]] 이식: f·o 탭, e 파일 피커, y lazygit, u yazi, space 복사 모드
------------------------------------------------------------------------
local TERM = "com.superlogical.terminal"
local SHELL = TERM .. ".shell"
local BIN = "/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin"

-- 지금 pane 의 실제 작업 폴더(전면 프로그램 cwd → 셸이 알린 pwd → 홈)
local function pane_cwd(ctx)
  local ok, p = pcall(rex.block.call, TERM, "process", { block_id = ctx.block_id })
  if ok and type(p) == "table" and p.foreground and p.foreground.cwd then
    return p.foreground.cwd
  end
  local ok2, w = pcall(rex.block.call, TERM, "pwd", { block_id = ctx.block_id })
  if ok2 and type(w) == "table" and type(w.pwd) == "string" then
    local path = w.pwd:gsub("^file://[^/]*", ""):gsub("%%(%x%x)", function(h)
      return string.char(tonumber(h, 16))
    end)
    if path ~= "" then return path end
  end
  return os.getenv("HOME")
end

local function sh_out(cmd)
  local r = rex.exec({ "/bin/sh", "-c", cmd }, { env = { PATH = BIN }, timeout = 5 })
  if r and r.ok then return (r.stdout or ""):gsub("%s+$", "") end
  return ""
end

-- 화면 가운데 떠 있는 팝업 pane(프로그램이 끝나면 닫힘)
local function popup(ctx, command, cwd, w, h, env)
  return rex.call("session.new_layer", {
    session_id = ctx.session_id,
    bounds = { (1 - w) / 2, (1 - h) / 2, w, h },
    focus = true,
    layout = { block = { flavor = SHELL, options = {
      command = command, cwd = cwd, path_prepend = { "/opt/homebrew/bin" }, env = env,
    } } },
  })
end

-- f / o: tmux main 세션·herdr tz 워크스페이스처럼, 라벨 tz 세션에 zoxide tz 폴더로 새 탭.
-- o 는 탭을 연 뒤 MAIN_AI_CMD(fish 변수, 기본 cl)를 입력한다.
local function tz_dir()
  local dir = sh_out("zoxide query tz 2>/dev/null")
  if dir == "" then dir = os.getenv("HOME") end
  return dir
end

local function ai_cmd()
  local cmd = sh_out("fish -c 'echo $MAIN_AI_CMD' 2>/dev/null")
  if cmd == "" then cmd = "cl" end
  return cmd
end

local function tz_layout(ai)
  local opts = { cwd = tz_dir() }
  if ai then opts.initial_input = ai_cmd() .. "\n" end
  return { block = { flavor = SHELL, options = opts } }
end

-- 액션 안의 rex.call 은 *지금 보고 있는 세션의 서버*로 가고(lua 세션이면 lua),
-- rex.exec 와 rex.client.queue 의 session.select 는 맥 기준이다.
-- 원격 여부는 맥 CLI 로 얻은 맥 host_id 와 지금 서버의 host_id 를 비교해 가린다.
local REX = os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local function mac_rex(args)
  return sh_out("'" .. REX .. "' --autostart=false " .. args)
end

local mac_host_id
local function on_remote_server()
  mac_host_id = mac_host_id or mac_rex("server status --json | jq -r .host_id")
  local w = rex.call("server.status", {})
  return mac_host_id ~= "" and w ~= nil and w.host_id ~= mac_host_id
end

local function tz_sid()
  for _, s in ipairs(rex.call("session.list", {}).sessions or {}) do
    if s.label == "tz" then return s.session_id end
  end
end

-- 앱은 서버의 활성 창 변화나 session.select 의 window_id 로는 새 탭을 띄우지 않는다.
-- 그래서 세션의 탭 순서에서 새 창의 번호(1부터)를 찾아 앱 액션 client.tab.goto 로 간다.
-- client.tab.goto 는 앱이 지금 보고 있는 세션 안에서 움직인다.
-- 로컬 서버는 응답이 빨라 앱이 새 창 이벤트를 받기 전에 goto 가 돌 수 있으니 잠깐 기다린다.
local TAB_LOG = os.getenv("HOME") .. "/.local/state/rex-main-tab.log"
local function tab_log(msg)
  rex.exec({ "/bin/sh", "-c", 'mkdir -p "$(dirname "$1")"; printf "%s %s\\n" "$(date +%H:%M:%S)" "$2" >> "$1"', "sh", TAB_LOG, msg },
    { env = { PATH = BIN }, timeout = 2 })
end

local function goto_window(sid, window_id)
  pcall(rex.call, "session.focus_window", { session_id = sid, window_id = window_id })
  -- init.lua 환경에는 rex.sleep 이 없다(스크립트 전용). 그래서 셸 sleep 으로 기다린다.
  rex.exec({ "/bin/sleep", "0.3" }, { timeout = 2 })
  local view = rex.call("session.view", { session_id = sid })
  local index = -1
  local n = 0
  for i, w in ipairs((view and view.windows) or {}) do
    n = i
    if w.window_id == window_id then index = i end
  end
  local ok, err = pcall(rex.client.queue, "client.tab.goto", { index = index })
  tab_log(string.format("goto sid=%s win=%s index=%d/%d active=%s queue=%s",
    sid:sub(-6), window_id:sub(-6), index, n, tostring(view and view.active_window_id):sub(-6),
    ok and "ok" or tostring(err)))
end

-- tz 세션(이미 보고 있는 상태)에 새 창을 만들고 그 탭을 띄운다
local function tz_tab_here(ctx, ai)
  local sid = tz_sid() or ctx.session_id
  local win, err = rex.call("session.new_window", { session_id = sid, layout = tz_layout(ai), focus = true })
  if not win then error("main_tab: " .. tostring(err)) end
  goto_window(sid, win.window_id)
end

-- 원격(m1 등) 세션에서 누른 경우: 그 원격 서버의 지금 세션에 새 탭을 연다.
-- 맥 경로(zoxide tz)는 원격에 없을 수 있으니 지금 pane 의 원격 cwd 를 쓴다.
-- rex.client.queue("session.select") 는 맥 기준이라 원격 session_id 를 못 찾고
-- Action Failed 가 난다. 그래서 포커스는 goto_window(탭 번호 이동)로 옮긴다.
local function main_tab_from_remote(ctx, ai)
  local opts = { cwd = pane_cwd(ctx) }
  if ai then opts.initial_input = ai_cmd() .. "\n" end
  local win, err = rex.call("session.new_window", {
    session_id = ctx.session_id,
    layout = { block = { flavor = SHELL, options = opts } },
    focus = true,
  })
  if not win then error("main_tab: " .. tostring(err)) end
  goto_window(ctx.session_id, win.window_id)
end

local function main_tab(ctx, ai)
  local remote = on_remote_server()
  tab_log(string.format("main_tab ctx_sid=%s remote=%s", tostring(ctx.session_id):sub(-6), tostring(remote)))
  if remote then return main_tab_from_remote(ctx, ai) end
  local sid = tz_sid()
  tab_log("local tz_sid=" .. tostring(sid):sub(-6))
  if not sid then
    local s, err = rex.call("session.create", { label = "tz", initial_windows = { { layout = tz_layout(ai) } } })
    if not s then error("main_tab: " .. tostring(err)) end
    rex.client.queue("session.select", { session_id = s.session_id })
  elseif ctx.session_id == sid then
    tz_tab_here(ctx, ai)
  else
    -- 다른 세션에서 만들면 앱이 새 창을 모른 채 tz 의 예전 탭을 띄운다.
    -- 그래서 먼저 tz 로 넘어간 뒤, 거기서 *_here 액션으로 새 탭을 만든다.
    rex.client.queue("session.select", { session_id = sid })
    rex.client.queue(ai and "main_ai_tab_here" or "main_tab_here")
  end
end

rex.action{ name = "main_tab", title = "New Tab in tz",
  run = function(ctx) main_tab(ctx, false) end }
rex.action{ name = "main_ai_tab", title = "New AI Tab in tz",
  run = function(ctx) main_tab(ctx, true) end }
rex.action{ name = "main_tab_here", title = "New tz Tab Here",
  run = function(ctx) tz_tab_here(ctx, false) end }
rex.action{ name = "main_ai_tab_here", title = "New tz AI Tab Here",
  run = function(ctx) tz_tab_here(ctx, true) end }

-- e: fd+fzf 로 파일을 골라 원래 pane 에 경로를 넣는다(agent 면 @경로)
rex.action{ name = "file_picker", title = "File Picker",
  run = function(ctx)
    popup(ctx, { os.getenv("HOME") .. "/.config/rex/file-picker.sh" }, pane_cwd(ctx), 0.7, 0.7,
      { REX_TARGET_BLOCK = ctx.block_id })
  end }

rex.action{ name = "lazygit_popup", title = "lazygit",
  run = function(ctx) popup(ctx, { "lazygit" }, pane_cwd(ctx), 0.9, 0.85) end }
rex.action{ name = "yazi_popup", title = "yazi",
  run = function(ctx) popup(ctx, { "yazi" }, pane_cwd(ctx), 0.9, 0.85) end }

local herdr_cmds = {
  { "f", "main_tab" },
  { "o", "main_ai_tab" },
  { "e", "file_picker" },
  { "y", "lazygit_popup" },
  { "u", "yazi_popup" },
}
for _, b in ipairs(herdr_cmds) do
  rex.bind("ctrl+t>" .. b[1], b[2])
  rex.bind("ctrl+t>ctrl+" .. b[1], b[2])
end

-- space: 키보드로 스크롤백 보기 (herdr copy_mode)
rex.bind("ctrl+t>space", "pane.copy_mode.enter")
rex.bind("ctrl+t>ctrl+space", "pane.copy_mode.enter")

------------------------------------------------------------------------
-- 한글 입력 상태용: 글자 대신 키 위치([KeyX])로 같은 동작을 한 번 더 묶는다
------------------------------------------------------------------------
local hangul = {
  { "s", "client.settings" },
  { "w", "session.switch" },
  { "g", "client.sidebar.activity.toggle" },
  { "c", "client.tab.new" },
  { "h", "pane.focus", { direction = "left" } },
  { "j", "pane.focus", { direction = "down" } },
  { "k", "pane.focus", { direction = "up" } },
  { "l", "pane.focus", { direction = "right" } },
  { "v", "pane.split", { direction = "right" } },
  { "x", "pane.close" },
  { "z", "pane.zoom" },
  { "r", "client.mode.enter", { name = "resize" } },
  { "b", "client.sidebar.toggle" },
  { "f", "main_tab" },
  { "o", "main_ai_tab" },
  { "e", "file_picker" },
  { "y", "lazygit_popup" },
  { "u", "yazi_popup" },
}
for _, b in ipairs(hangul) do
  local key = "[Key" .. string.upper(b[1]) .. "]"
  rex.bind("ctrl+[KeyT]>" .. key, b[2], b[3])
  rex.bind("ctrl+[KeyT]>ctrl+" .. key, b[2], b[3])
end
rex.bind("ctrl+[KeyT]>ctrl+[KeyT]", "pane.send_key", { key = "ctrl+t" })

-- 기호·특수 키도 한글 상태에선 prefix 가 ctrl+[KeyT] 로만 잡히니 같은 물리 키로 한 번 더 묶는다
local hangul_raw = {
  { "[Minus]", "pane.split", { direction = "down" } },
  { "ctrl+[Minus]", "pane.split", { direction = "down" } },
  { "ctrl+shift+[Minus]", "pane.split", { direction = "down" } },
  { "ctrl+[Slash]", "pane.split", { direction = "down" } },
  { "shift+[Quote]", "pane.split", { direction = "down" } },
  { "shift+[Digit5]", "pane.split", { direction = "right" } },
  { "[BracketLeft]", "client.tab.previous" },
  { "ctrl+[BracketLeft]", "client.tab.previous" },
  { "[BracketRight]", "client.tab.next" },
  { "ctrl+[BracketRight]", "client.tab.next" },
  { "ctrl+[Digit5]", "client.tab.next" },
  { "[Backspace]", "pane.focus", { direction = "left" } },
  { "[Space]", "pane.copy_mode.enter" },
  { "ctrl+[Space]", "pane.copy_mode.enter" },
}
for _, b in ipairs(hangul_raw) do
  rex.bind("ctrl+[KeyT]>" .. b[1], b[2], b[3])
end
