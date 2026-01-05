# claude.yazi

A Yazi plugin to launch Claude Code in three modes: **open**, **continue**, and **resume**.

## Installation

### Using `ya pkg add`

```bash
ya pkg add RyuX51/claude
```

### Manual

**Linux/macOS**

```bash
git clone https://github.com/RyuX51/claude.yazi.git \
  ~/.config/yazi/plugins/claude.yazi
```

**Windows**

```powershell
git clone https://github.com/RyuX51/claude.yazi.git `
  $env:APPDATA\yazi\config\plugins\claude.yazi
```

## Usage

Bind one of the following keymaps in your `keymap.toml` to launch Claude Code:

```toml
[[mgr.prepend_keymap]]
on   = [ "x", "o" ]
run  = "plugin claude open"
desc = "Open Claude Code"

[[mgr.prepend_keymap]]
on   = [ "x", "c" ]
run  = "plugin claude continue"
desc = "Continue last Claude session"

[[mgr.prepend_keymap]]
on   = [ "x", "r" ]
run  = "plugin claude resume"
desc = "Resume Claude session (picker)"
```

You can also invoke the plugin manually from the Yazi command prompt:

```text
:plugin claude open
:plugin claude continue
:plugin claude resume
```

Ensure that the `claude` executable is installed and on your `PATH`.

## Configuration

The plugin maps to Claude Code CLI flags. Available options in `setup`:

- `model`: Model to use (`--model`), e.g., `"sonnet"` or `"opus"`.
- `permissionMode`: Permission mode (`--permission-mode`): `acceptEdits`, `bypassPermissions`, `default`, `delegate`, `dontAsk`, or `plan`.
- `systemPrompt`: Custom system prompt (`--system-prompt`).
- `addDirs`: List of additional directories to allow tool access (`--add-dir`, repeatable).

Example `init.lua`:

```lua
require("claude").setup {
  model          = "sonnet",
  permissionMode = "default",
  systemPrompt   = nil,
  addDirs        = { "~/projects" },
}
```

When you press your keybinding, the plugin:

1. Builds a `claude` command line from your settings.
2. Applies a mode:
   - `open` → New session (no extra flags)
   - `continue` → `--continue` (resume last session)
   - `resume` → `--resume` (interactive session picker)
3. Hides the Yazi UI and spawns Claude Code; restores Yazi on exit.

## Requirements

Ensure Claude Code is installed:

```bash
npm install -g @anthropic-ai/claude-code
```

For more information, see the [Claude Code documentation](https://docs.anthropic.com/en/docs/claude-code).
