# scratchpad.nvim

> **Archived**: Superseded by [snag.nvim](https://github.com/throskam/snag.nvim).

A Neovim plugin for writing notes and sending them to external applications (e.g. coding agents).

> **Disclaimer**: This plugin is developed for personal use and is tailored to my specific workflow. Use it at your own risk. Features, API, and behavior may change without notice.

## Features

- **Add contextual notes** - Automatically captures current line or visual selection
- **Floating scratchpad window** - Edit notes in a dedicated markdown buffer
- **Send to tmux** - Pipe your notes to a tmux pane with fuzzy selection
- **Ephemeral storage** - Notes live only for the current Neovim session
- **ESC to close** - Press ESC to close the floating window (normal/insert mode)

## Installation

```lua
{
  "throskam/scratchpad.nvim",
  keys = {
    { "<leader>ns", function() require("scratchpad").open() end, desc = "Open scratchpad" },
    { "<leader>na", function() require("scratchpad").add() end, mode = { "n", "v" }, desc = "Add note" },
    { "<leader>nt", function() require("scratchpad").tmux_send() end, desc = "Send to tmux" },
    { "<leader>nc", function() require("scratchpad").tmux_send(true) end, desc = "Send & clear" },
  },
  opts = {},
}
```

## Configuration

```lua
require("scratchpad").setup({
  auto_clear = false,  -- Clear scratchpad after sending to tmux
  send_prompt = "You are an expert software engineer and code review assistant.",
})
```

## API

### `scratchpad.add()`

Opens the scratchpad and adds a new note. Automatically detects:

- **Normal mode**: Current line
- **Visual mode**: Selected range

```lua
require("scratchpad").add()
```

Example note (added from `src/main.rs:10` in normal mode):

````
## src/main.rs:10-14

```rust
fn shape_name(s: &Shape) -> &str {
    if let Circle(_) = s { "circle" }
    else if let Square(_) = s { "square" }
    else { "unknown" }
}
```

Use a match expression instead.
````

### `scratchpad.open()`

Open or focus the scratchpad floating window.

### `scratchpad.close()`

Close the window (buffer content is preserved). ESC key also closes.

### `scratchpad.tmux_send(clear_after?)`

Send content to tmux. Shows picker if multiple panes exist.

- `clear_after?` (boolean): Clear after sending

```lua
require("scratchpad").tmux_send()       -- interactive
require("scratchpad").tmux_send(true)   -- send & clear
```

### `scratchpad.clear()`

Clear all content.

### `scratchpad.setup(config)`

Initialize plugin with config (also callable via `opts` in lazy.nvim).

## Development

```bash
make test      # Run tests
make lint      # Run luacheck
make fmt       # Format code
```

## License

MIT
