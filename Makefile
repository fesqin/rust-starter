# Doc-ID: MAKEFILE-RUST-STARTER
# Version: 1.0.2
# Updated-UTC: 2026-12-22T11:00:15Z

SHELL := /bin/sh
CARGO ?= cargo
BINARY := rust-starter
COVERAGE_MIN ?= 80
CARGO_AUDIT_VERSION ?= 0.23.0
CARGO_LLVM_COV_VERSION ?= 0.9.4
HADOLINT_VERSION ?= v2.17.0
TOOLS_BIN := $(CURDIR)/bin

ifeq ($(OS),Windows_NT)
    EXE := .exe
    HADOLINT_OS := windows
    HADOLINT_ARCH := x86_64
else
    EXE :=
    HADOLINT_OS := $(shell uname -s | sed 's/Darwin/macos/;s/Linux/linux/')
    HADOLINT_ARCH := $(shell uname -m | sed 's/aarch64/arm64/')
endif

CARGO_AUDIT := $(TOOLS_BIN)/cargo-audit$(EXE)
CARGO_LLVM_COV := $(TOOLS_BIN)/cargo-llvm-cov$(EXE)
HADOLINT := $(TOOLS_BIN)/hadolint$(EXE)

.PHONY: build clean coverage coverage-check dockerlint help install-pre-commit lint lint-fix \
	pre-commit run test tools vuln

.DEFAULT_GOAL := build

run: ## Run app
	@$(CARGO) run --locked --bin $(BINARY)

build: ## Build the binary into bin/
	@mkdir -p bin
	@$(CARGO) build --locked --release --bin $(BINARY)
	@cp target/release/$(BINARY)$(EXE) bin/$(BINARY)$(EXE)

test: ## Run unit, integration, and doc tests
	@$(CARGO) test --locked --workspace

coverage: $(CARGO_LLVM_COV) ## Generate a code coverage report
	@$(CARGO_LLVM_COV) llvm-cov --locked --workspace

coverage-check: $(CARGO_LLVM_COV) ## Enforce the coverage floor
	@$(CARGO_LLVM_COV) llvm-cov --locked --workspace --fail-under-lines $(COVERAGE_MIN)

lint: ## Check formatting and run Clippy
	@$(CARGO) fmt --all -- --check
	@$(CARGO) clippy --locked --workspace --all-targets --all-features

lint-fix: ## Apply formatting and Clippy autofixes
	@$(CARGO) fmt --all
	@$(CARGO) clippy --locked --workspace --all-targets --all-features --fix --allow-dirty --allow-no-vcs

vuln: $(CARGO_AUDIT) ## Scan dependencies for known vulnerabilities
	@$(CARGO_AUDIT) audit

dockerlint: $(HADOLINT) ## Lint the Dockerfile with hadolint
	@$(HADOLINT) -c .hadolint.yaml Dockerfile

pre-commit: ## Run mandatory checks before commit
	@$(MAKE) lint test coverage-check dockerlint

$(CARGO_AUDIT):
	@mkdir -p $(TOOLS_BIN)
	@$(CARGO) install --locked --version $(CARGO_AUDIT_VERSION) --root $(TOOLS_BIN)/.cargo-audit cargo-audit
	@cp $(TOOLS_BIN)/.cargo-audit/bin/cargo-audit$(EXE) $@
	@rm -rf $(TOOLS_BIN)/.cargo-audit

$(CARGO_LLVM_COV):
	@mkdir -p $(TOOLS_BIN)
	@$(CARGO) install --locked --version $(CARGO_LLVM_COV_VERSION) --root $(TOOLS_BIN)/.cargo-llvm-cov cargo-llvm-cov
	@cp $(TOOLS_BIN)/.cargo-llvm-cov/bin/cargo-llvm-cov$(EXE) $@
	@rm -rf $(TOOLS_BIN)/.cargo-llvm-cov

$(HADOLINT):
	@mkdir -p $(TOOLS_BIN)
	@curl -fsSL -o $@ https://github.com/hadolint/hadolint/releases/download/$(HADOLINT_VERSION)/hadolint-$(HADOLINT_OS)-$(HADOLINT_ARCH)$(EXE)
	@chmod +x $@

tools: $(CARGO_AUDIT) $(CARGO_LLVM_COV) $(HADOLINT) ## Install pinned dev tools into bin/

clean: ## Remove built binaries, coverage output, and installed tools
	@rm -rf bin target/llvm-cov target/llvm-cov-target

install-pre-commit: ## Point git at the tracked hooks directory
	@git config --local core.hooksPath .githooks
	@echo "core.hooksPath = $$(git config core.hooksPath)"

help: ## Display this help screen
	@grep -h -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-22s\033[0m %s\n", $$1, $$2}'
