# AGENTS.md

## Project Overview

scratchpad.nvim is a Neovim plugin for writing notes and sending them to external applications (e.g., coding agents). It captures code context and sends notes to tmux for AI-assisted analysis.

## Project Structure

```
lua/scratchpad/
├── init.lua     -- Main module entry point
├── config.lua  -- Configuration handling
├── window.lua  -- Floating window/buffer management
├── edit.lua    -- Context capture and formatting
└── tmux.lua    -- Tmux integration
```

## Development Commands

```bash
make test      # Run busted test suite
make lint      # Run luacheck
make fmt       # Format code with stylua
```

## Code Style

- **Language**: Pure Lua (no external dependencies)
- **Indent**: 2 spaces
- **Quotes**: Double quotes preferred
- **Column width**: 120 characters
- **Formatter**: stylua (see stylua.toml)
- **Linter**: luacheck (see .luacheckrc)

## Configuration

```lua
require("scratchpad").setup({
  auto_clear = false,  -- boolean
  send_prompt = "string",         -- Prompt sent before content
})
```

## API

| Function | Description |
|----------|-------------|
| `setup(config)` | Initialize plugin |
| `open()` | Open/focus scratchpad window |
| `close()` | Close window (buffer preserved) |
| `add()` | Add note with current line/selection |
| `tmux_send(clear_after?)` | Send content to tmux pane |
| `clear()` | Clear all content |
| `config` | Current configuration |

## Testing

Tests use busted with a custom Neovim shim. Run tests with `make test`.

Key patterns:

- Mock `vim.api.*` functions using the nvim-shim
- Use `vim.deepcopy()` for config tests
- Test file/line extraction with various modes (n, v, V)

## Common Tasks

### Running lint/typecheck

Always run after code changes:

```bash
make lint
```

### Running tests

```bash
make test
```

### Adding a new module

1. Create `lua/scratchpad/<module>.lua`
1. Export functions in module table
1. Add tests in `tests/<module>_spec.lua`
1. Import in `init.lua` if exposing public API
