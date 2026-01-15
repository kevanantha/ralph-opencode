#!/bin/bash
# Ralph Wiggum: Single Iteration (OpenCode Port)
#
# Run ONE iteration for testing before going AFK.
#
# Usage:
#   ./ralph-once.sh                    # Single iteration in current dir
#   ./ralph-once.sh /path/to/project   # Single iteration in specific project
#   ./ralph-once.sh -m opencode/gpt-5  # Use specific model

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Source common functions
source "$SCRIPT_DIR/ralph-common.sh"

# Override max iterations to 1
MAX_ITERATIONS=1

# Parse arguments
WORKSPACE=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--model)
      MODEL="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: ./ralph-once.sh [-m MODEL] [workspace]"
      echo ""
      echo "Run a single Ralph iteration for testing."
      exit 0
      ;;
    -*)
      echo "Unknown option: $1"
      exit 1
      ;;
    *)
      WORKSPACE="$1"
      shift
      ;;
  esac
done

# Resolve workspace
if [[ -z "$WORKSPACE" ]]; then
  WORKSPACE="$(pwd)"
else
  WORKSPACE="$(cd "$WORKSPACE" && pwd)"
fi

# Show banner
show_banner
echo "🧪 Single iteration mode (testing)"
echo ""

# Check prerequisites
if ! check_prerequisites "$WORKSPACE"; then
  exit 1
fi

# Initialize .ralph directory
init_ralph_dir "$WORKSPACE"

echo "Workspace: $WORKSPACE"
echo "Model:     $MODEL"
echo ""

# Run single iteration
run_ralph_loop "$WORKSPACE" "$SCRIPT_DIR"
