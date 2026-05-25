SHELL := /bin/bash

SH_FILES := $(shell find . -type f \( -name '*.sh' -o -name '*.bash' \) -not -path './.git/*' -not -path './.stoobz/*' 2>/dev/null)

.PHONY: help fmt lint check fmt-check tools

help:
	@echo "Available targets:"
	@echo "  fmt        - format shell files with shfmt (in-place)"
	@echo "  fmt-check  - check formatting without modifying files"
	@echo "  lint       - run shellcheck against all shell files"
	@echo "  check      - fmt-check + lint (pre-commit gate)"
	@echo "  tools      - verify required tools are installed"

tools:
	@command -v shfmt >/dev/null 2>&1 || { echo "shfmt missing: brew install shfmt"; exit 1; }
	@command -v shellcheck >/dev/null 2>&1 || { echo "shellcheck missing: brew install shellcheck"; exit 1; }

fmt: tools
	@if [ -z "$(SH_FILES)" ]; then echo "no shell files yet"; else shfmt -w -i 2 -ci -bn $(SH_FILES); fi

fmt-check: tools
	@if [ -z "$(SH_FILES)" ]; then echo "no shell files yet"; else shfmt -d -i 2 -ci -bn $(SH_FILES); fi

lint: tools
	@if [ -z "$(SH_FILES)" ]; then echo "no shell files yet"; else shellcheck $(SH_FILES); fi

check: fmt-check lint
