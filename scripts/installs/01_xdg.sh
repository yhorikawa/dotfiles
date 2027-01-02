#!/usr/bin/env bash

set -euo pipefail

# Source common utilities
if [[ -z "${SCRIPT_DIR:-}" ]]; then
	SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
	readonly SCRIPT_DIR
fi
# shellcheck source=/dev/null
source "$(dirname "$SCRIPT_DIR")/install_utils.sh"

# Initialize common variables
initialize_environment_vars

# XDG directory pairs (type:path)
XDG_DIRS=(
	"cache:${HOME_DIR}/.cache/zsh"
	"state:${HOME_DIR}/.local/state/zsh"
	"data:${HOME_DIR}/.local/share/zsh"
	"state:${HOME_DIR}/.local/state/vim"
	"completions:${HOME_DIR}/.local/share/zsh/completions"
)

install() {
	log_info "Creating XDG directories..."

	for pair in "${XDG_DIRS[@]}"; do
		dir="${pair#*:}"
		ensure_directory_exists "$dir"
	done
}

install
