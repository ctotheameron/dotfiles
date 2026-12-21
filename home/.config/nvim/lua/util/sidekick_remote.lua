-- Point sidekick's tmux backend at pomme's tmux while travelling.
--
-- On the Mac, sidekick would otherwise list and attach the Mac's own tmux
-- sessions. While `travel-sync on` is active it instead shows pomme's sessions
-- (hydra's agents included), attaches them over ssh, and sends prompts to them,
-- so the session picker matches the one on pomme.
--
-- Off by default and inert on pomme. It turns on when:
--   * ~/.local/state/travel-sync/active exists (travel-sync writes the ssh host
--     into it on `on` and removes it on the last `off`), or
--   * $SIDEKICK_REMOTE is set to an ssh host. SIDEKICK_REMOTE=0 forces it off.
-- The check runs on every call, so toggling needs no nvim restart.
--
-- The link can be slow (hundreds of ms per round trip, so an ssh call takes
-- seconds), and sidekick calls its backend synchronously. So nothing here waits
-- on ssh while you type: the session list is cached and refreshed in the
-- background (one ssh call, every 20s and whenever it's older than 5s when
-- sidekick asks), and prompts are sent through an ordered background queue.
-- Right after nvim starts the list is empty for a few seconds.
--
-- Paths: a pomme session's cwd is shown as the matching Mac path, so toggling
-- claude in ~/Projects/nova/.worktrees/nova-events finds the agent running in
-- pomme's nova-zinc. The matches come from travel-sync's mutagen sessions, plus
-- pomme's ~/Projects mapped onto this machine's ~/Projects. Paths in text sent
-- to a session are mapped back the other way.

local M = {}

-- Set when the last background refresh failed. Check with:
--   :lua print(require("util.sidekick_remote").last_error)
M.last_error = nil ---@type string?

local MARKER = vim.fn.expand("~/.local/state/travel-sync/active")

---@return string?
local function host()
  local env = vim.env.SIDEKICK_REMOTE
  if env == "0" then
    return nil
  end
  if env and env ~= "" then
    return env
  end
  local f = io.open(MARKER)
  if not f then
    return nil
  end
  local line = f:read("*l")
  f:close()
  return line and line ~= "" and line or nil
end

-- A ControlMaster keeps one ssh connection open, since sidekick polls tmux often.
local function ssh(h, tty)
  local cmd = {
    "ssh",
    "-o", "BatchMode=yes",
    "-o", "ConnectTimeout=5",
    "-o", "ControlMaster=auto",
    "-o", "ControlPath=" .. vim.fn.expand("~/.ssh/cm-sidekick-%C"),
    "-o", "ControlPersist=10m",
  }
  if tty then
    table.insert(cmd, "-t")
  end
  table.insert(cmd, h)
  return cmd
end

---@param argv string[]
local function quote(argv)
  return table.concat(vim.tbl_map(vim.fn.shellescape, argv), " ")
end

---@param h string
---@param argv string[]
---@param tty? boolean
local function remote_argv(h, argv, tty)
  local cmd = ssh(h, tty)
  table.insert(cmd, quote(argv))
  return cmd
end

-- Newest result of the background refresh.
local state = { sessions = {}, at = 0, busy = false, home = nil } ---@type { sessions: table[], at: number, busy: boolean, home: string? }

M.state = state

-- Path pairs { local, remote }, longest remote path first.
local cache = { at = 0, pairs = {} } ---@type { at: number, pairs: string[][] }

local function path_pairs()
  if vim.uv.now() - cache.at < 30000 then
    return cache.pairs
  end

  local ret = {} ---@type string[][]

  if vim.fn.executable("mutagen") == 1 then
    local res = vim.system({ "mutagen", "sync", "list", "--template", "{{json .}}" }, { text = true }):wait(2000)
    local ok, list = pcall(vim.json.decode, res.stdout or "[]")
    for _, s in ipairs(ok and list or {}) do
      if s.alpha and s.beta and s.alpha.protocol == "local" and s.beta.protocol == "ssh" then
        ret[#ret + 1] = { s.alpha.path, s.beta.path }
      end
    end
  end

  if state.home then
    ret[#ret + 1] = { vim.fn.expand("~/Projects"), state.home .. "/Projects" }
  end

  table.sort(ret, function(a, b)
    return #a[2] > #b[2]
  end)
  cache = { at = vim.uv.now(), pairs = ret }
  return ret
end

---@param path string
---@param from 1|2 index to match on; the other index is the result
local function map_path(path, from)
  local to = from == 1 and 2 or 1
  for _, p in ipairs(path_pairs()) do
    local src = p[from]
    if path == src or vim.startswith(path, src .. "/") then
      return p[to] .. path:sub(#src + 1)
    end
  end
  return path
end

local PANE_FORMAT =
  "#{session_id}:#{pane_id}:#{pane_pid}:#{session_name}:#{?pane_current_path,#{pane_current_path},#{pane_start_path}}"

-- Runs in the main loop, since matching tools needs vim.regex.
---@param lines string[]
local function parse(lines)
  local Config = require("sidekick.config")
  local tools = Config.tools()

  state.home = lines[1]

  local panes, procs, children = {}, {}, {}
  local in_ps = false
  for i = 2, #lines do
    local line = lines[i]
    if line == "@@ps" then
      in_ps = true
    elseif not in_ps then
      local _, id, pid, name, cwd = line:match("^(%$%d+):(%%%d+):(%d+):(.-):(.*)$")
      if id then
        panes[#panes + 1] = { id = id, pid = tonumber(pid), name = name, cwd = cwd }
      end
    else
      local pid, ppid, args = line:match("^%s*(%d+)%s+(%d+)%s+(.*)$")
      if pid then
        pid, ppid = tonumber(pid), tonumber(ppid)
        procs[pid] = { pid = pid, ppid = ppid, cmd = args }
        children[ppid] = children[ppid] or {}
        table.insert(children[ppid], pid)
      end
    end
  end

  local ret = {}
  for _, pane in ipairs(panes) do
    local todo, pids, found = { pane.pid }, {}, nil
    while #todo > 0 do
      local pid = table.remove(todo, 1)
      pids[#pids + 1] = pid
      local proc = procs[pid]
      if proc and not found then
        for _, tool in pairs(tools) do
          if tool:is_proc(proc) then
            found = tool
            break
          end
        end
      end
      vim.list_extend(todo, children[pid] or {})
    end

    if found then
      ret[#ret + 1] = {
        id = ("tmux %d"):format(pane.pid),
        cwd = map_path(pane.cwd, 2),
        tool = found,
        tmux_pane_id = pane.id,
        tmux_pid = pane.pid,
        mux_session = pane.name,
        pids = pids,
      }
    end
  end
  return ret
end

-- One ssh call fetches everything. A failure keeps the old list.
---@param h string
local function refresh(h)
  if state.busy then
    return
  end
  state.busy = true
  local cmd = ssh(h)
  table.insert(
    cmd,
    'echo "$HOME"; tmux list-panes -a -F '
      .. vim.fn.shellescape(PANE_FORMAT)
      .. '; echo @@ps; ps -u "$USER" -ww -o pid,ppid,args'
  )
  vim.system(cmd, { text = true }, function(res)
    vim.schedule(function()
      state.busy = false
      if res.code ~= 0 or not res.stdout then
        M.last_error = ("ssh exited %s: %s"):format(res.code, res.stderr or "")
        return
      end
      local ok, sessions = pcall(parse, vim.split(res.stdout, "\n", { plain = true, trimempty = true }))
      if ok then
        M.last_error = nil
        state.sessions, state.at = sessions, vim.uv.now()
        cache.at = 0 -- the pomme home may be new
      else
        M.last_error = tostring(sessions)
      end
    end)
  end)
end

-- Commands for pomme run one at a time, so a prompt always lands before its Enter.
local queue, running = {}, false

local function pump()
  if running or #queue == 0 then
    return
  end
  running = true
  local job = table.remove(queue, 1)
  vim.system(job.cmd, { stdin = job.stdin, text = true }, function(res)
    vim.schedule(function()
      running = false
      if res.code ~= 0 then
        vim.notify("sidekick remote: " .. (res.stderr or "command failed"), vim.log.levels.WARN)
      end
      pump()
    end)
  end)
end

---@param cmd string[]
---@param stdin? string
local function enqueue(cmd, stdin)
  queue[#queue + 1] = { cmd = cmd, stdin = stdin }
  pump()
end

function M.setup()
  local util = require("sidekick.util")
  local tmux = require("sidekick.cli.session.tmux")

  -- Anything else sidekick runs through tmux (pane dumps) goes over ssh. It
  -- blocks, but only on the rare calls that need the answer.
  local exec = util.exec
  util.exec = function(cmd, opts)
    local h = host()
    if h and cmd[1] == "tmux" then
      cmd = remote_argv(h, cmd)
    end
    return exec(cmd, opts)
  end

  -- Served from the cache. Sidekick turns these tables into sessions in place,
  -- so each call gets copies.
  local sessions = tmux.sessions
  tmux.sessions = function(...)
    local h = host()
    if not h then
      return sessions(...)
    end
    if vim.uv.now() - state.at > 5000 then
      refresh(h)
    end
    return vim.tbl_map(function(s)
      return vim.tbl_extend("force", {}, s)
    end, state.sessions)
  end

  -- The pane's pid belongs to pomme, so nvim can't check it.
  local is_running = tmux.is_running
  tmux.is_running = function(self)
    if host() then
      return true
    end
    return is_running(self)
  end

  -- TERM is set because the Mac's terminal (ghostty) has no terminfo on pomme,
  -- and tmux refuses to start without one. -u makes tmux assume UTF-8: an ssh
  -- command has no LANG on pomme, so without it tmux draws icons as underscores.
  local attach = tmux.attach
  tmux.attach = function(self)
    local h = host()
    if not h then
      return attach(self)
    end
    if self.mux_session then
      local argv = { "env", "TERM=xterm-256color", "tmux", "-u", "attach-session", "-t", "=" .. self.mux_session }
      return { cmd = remote_argv(h, argv, true) }
    end
  end

  -- A new session starts on pomme too, in the pomme path matching this cwd.
  local start = tmux.start
  tmux.start = function(self)
    local h = host()
    if not h then
      return start(self)
    end
    local cwd = map_path(self.cwd, 1)
    local cmd = { "env", "TERM=xterm-256color", "tmux", "-u", "new", "-A", "-s", self.id, "-c", cwd }
    self:add_cmd(cmd)
    vim.list_extend(cmd, { ";", "set-option", "status", "off" })
    vim.list_extend(cmd, { ";", "set-option", "detach-on-destroy", "on" })
    -- A login shell, so pomme's PATH has the claude shim.
    local script = "cd " .. vim.fn.shellescape(cwd) .. " && exec " .. quote(cmd)
    return { cmd = remote_argv(h, { "bash", "-lc", script }, true) }
  end

  -- Prompts mention Mac paths; the agent on pomme needs pomme's. The paste is
  -- one tmux invocation (";" chains commands), sent in the background.
  local send = tmux.send
  tmux.send = function(self, text)
    local h = host()
    if not h then
      return send(self, text)
    end
    for _, p in ipairs(path_pairs()) do
      text = text:gsub(vim.pesc(p[1]), (p[2]:gsub("%%", "%%%%")))
    end
    local pane = self.tmux_pane_id
    local buffer = "sidekick-" .. pane
    local argv = { "tmux" }
    if self.tool.mux_focus then
      -- Some TUIs ignore input until they see a focus-in event.
      vim.list_extend(argv, { "send-keys", "-t", pane, "Escape", "[", "I", ";" })
    end
    vim.list_extend(argv, { "load-buffer", "-b", buffer, "-", ";", "paste-buffer", "-b", buffer, "-d", "-r", "-t", pane })
    enqueue(remote_argv(h, argv), text)
  end
  local submit = tmux.submit
  tmux.submit = function(self)
    local h = host()
    if not h then
      return submit(self)
    end
    enqueue(remote_argv(h, { "tmux", "send-keys", "-t", self.tmux_pane_id, "Enter" }))
  end

  -- Warm the cache, and keep it warm while travelling.
  local function tick()
    local h = host()
    if h then
      refresh(h)
    end
  end
  vim.schedule(tick)
  local timer = assert(vim.uv.new_timer())
  timer:start(20000, 20000, vim.schedule_wrap(tick))
  vim.api.nvim_create_autocmd("FocusGained", { callback = tick })
end

return M
