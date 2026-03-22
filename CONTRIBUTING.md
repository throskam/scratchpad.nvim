# Contributing to scratchpad.nvim

Thank you for your interest in contributing!

## Development Setup

```bash
# Install dependencies
luarocks --local install busted
luarocks --local install luacheck

# Run tests
make test

# Run linter
make lint

# Format code
make fmt
```

## Pull Requests

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/my-feature`)
3. Make your changes
4. Run tests and linting (`make test && make lint`)
5. Commit your changes
6. Push to your fork
7. Open a Pull Request

## Code Style

- Follow existing conventions in the codebase
- Use 2-space indentation
- Prefer double quotes
- Run `make fmt` before committing
