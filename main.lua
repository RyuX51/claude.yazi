--- @since 25.1.5

local M = {}

local defaults = {
  -- Core CLI options
  model          = nil, -- maps to: --model <alias|full-name>
  permissionMode = nil, -- maps to: --permission-mode (acceptEdits|bypassPermissions|default|delegate|dontAsk|plan)
  systemPrompt   = nil, -- maps to: --system-prompt
  addDirs        = {},  -- maps to: --add-dir (repeatable)
}

-- Copy defaults into a working cfg
local cfg = {}
for k, v in pairs(defaults) do
  if type(v) == "table" then
    cfg[k] = { table.unpack(v) }
  else
    cfg[k] = v
  end
end

function M.setup(user_cfg)
  if type(user_cfg) ~= "table" then
    return
  end
  for k, v in pairs(user_cfg) do
    if cfg[k] ~= nil then
      cfg[k] = v
    end
  end
end

-- Build the `claude` Command with cfg options and mode
local function build_cmd(mode)
  local cmd = Command("claude")

  -- Core flags
  if cfg.model          then cmd:arg("--model"):arg(cfg.model) end
  if cfg.permissionMode then cmd:arg("--permission-mode"):arg(cfg.permissionMode) end
  if cfg.systemPrompt   then cmd:arg("--system-prompt"):arg(cfg.systemPrompt) end
  for _, dir in ipairs(cfg.addDirs) do
    cmd:arg("--add-dir"):arg(dir)
  end

  -- Mode-specific flags
  if mode == "continue" then
    cmd:arg("--continue")
  elseif mode == "resume" then
    cmd:arg("--resume")
  end
  -- "open" mode: no extra flags (new session)

  -- Keep it interactive
  return cmd
    :stdin (Command.INHERIT)
    :stdout(Command.INHERIT)
    :stderr(Command.INHERIT)
end

--- Entry point: job.args[1] must be "open", "continue" or "resume"
function M.entry(_, job)
  local mode = job.args[1]
  assert(
    mode == "open" or mode == "continue" or mode == "resume",
    "claude.yazi: invalid mode: " .. tostring(mode)
  )
  local permit = ya.hide()  -- hide the Yazi UI

  local child, err = build_cmd(mode):spawn()
  if not child then
    ya.notify {
      title   = "claude.yazi",
      content = "Install Claude Code: npm install -g @anthropic-ai/claude-code",
      level   = "error",
      timeout = 5,
    }
    permit:drop()
    return
  end

  child:wait()  -- block until exit
  permit:drop()
end

return M
