.PHONY: test lint fmt check-deps help

help:
	@echo "Available targets:"
	@echo "  test         - Run busted tests"
	@echo "  lint         - Run luacheck linter"
	@echo "  fmt          - Format Lua files with stylua"
	@echo "  check-deps   - Check if required tools are installed"
	@echo "  install-deps - Install required dependencies"

check-deps:
	@echo "Checking dependencies..."
	@which nvim > /dev/null && echo "  [OK] nvim" || echo "  [MISSING] nvim"
	@which stylua > /dev/null && echo "  [OK] stylua" || echo "  [MISSING] stylua"
	@which luacheck > /dev/null && echo "  [OK] luacheck" || echo "  [MISSING] luacheck"
	@which busted > /dev/null && echo "  [OK] busted" || echo "  [MISSING] busted"

install-deps:
	@echo "Installing dependencies..."
	@luarocks install busted && echo "  [OK] busted installed"
	@luarocks install luacheck && echo "  [OK] luacheck installed"

test: check-deps
	@echo "Running tests..."
	@eval $$(luarocks path --lua-version 5.1 --bin) && busted

lint:
	@echo "Running luacheck..."
	@luacheck lua tests

fmt:
	@echo "Formatting Lua files..."
	@stylua lua tests
