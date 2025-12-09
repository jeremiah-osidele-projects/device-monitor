SHELL := /bin/bash

.PHONY: lint

lint:
	@echo "🔍 Running ShellCheck..."
	shellcheck scripts/device_monitor.sh
	@echo "✅ Linting complete!"
