#!/bin/bash
# Ralph Wiggum for OpenCode: One-click installer
# Usage: curl -fsSL https://raw.githubusercontent.com/kevanantha/ralph-opencode/main/install.sh | bash

set -euo pipefail

REPO_RAW="${RALPH_REPO_RAW:-https://raw.githubusercontent.com/kevanantha/ralph-opencode/main}"

echo "======================================================================="
echo "  Ralph Wiggum Installer (OpenCode)"
echo "======================================================================="
echo ""

# Check if we're in a git repo
if ! git rev-parse --git-dir > /dev/null 2>&1; then
  echo "Warning: Not in a git repository."
  echo "   Ralph works best with git for state persistence."
  echo ""
  read -p "Continue anyway? [y/N] " -n 1 -r < /dev/tty
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Run 'git init' first, then try again."
    exit 1
  fi
fi

# Check for opencode CLI
if ! command -v opencode &> /dev/null; then
  echo "Warning: opencode CLI not found."
  echo "   Install via: go install github.com/anomalyco/opencode@latest"
  echo "   Or see: https://opencode.ai/docs/installation"
  echo ""
fi

WORKSPACE_ROOT="$(pwd)"

# =============================================================================
# CREATE DIRECTORIES
# =============================================================================

echo "Creating directories..."
mkdir -p scripts/ralph
mkdir -p .ralph

# =============================================================================
# DOWNLOAD SCRIPTS
# =============================================================================

echo "Downloading Ralph scripts..."

SCRIPTS=(
  "ralph-common.sh"
  "ralph-loop.sh"
  "ralph-once.sh"
  "init-ralph.sh"
)

for script in "${SCRIPTS[@]}"; do
  echo "   Downloading $script..."
  if curl -fsSL "$REPO_RAW/scripts/$script" -o "scripts/ralph/$script" 2>/dev/null; then
    chmod +x "scripts/ralph/$script"
    echo "   Done: $script"
  else
    echo "   Warning: Could not download $script"
  fi
done

echo "Scripts installed to scripts/ralph/"

# =============================================================================
# INITIALIZE .ralph/ STATE
# =============================================================================

echo "Initializing .ralph/ state directory..."

cat > .ralph/guardrails.md << 'EOF'
# Ralph Guardrails (Signs)

> Lessons learned from past failures. READ THESE BEFORE ACTING.

## Core Signs

### Sign: Read Before Writing
- **Trigger**: Before modifying any file
- **Instruction**: Always read the existing file first
- **Added after**: Core principle

### Sign: Test After Changes
- **Trigger**: After any code change
- **Instruction**: Run tests to verify nothing broke
- **Added after**: Core principle

### Sign: Commit Checkpoints
- **Trigger**: Before risky changes
- **Instruction**: Commit current working state first
- **Added after**: Core principle

---

## Learned Signs

(Signs added from observed failures will appear below)

EOF

cat > .ralph/progress.md << 'EOF'
# Progress Log

> Updated by the agent after significant work.

## Summary

- Iterations completed: 0
- Current status: Initialized

## How This Works

Progress is tracked in THIS FILE, not in LLM context.
When context is rotated (fresh agent), the new agent reads this file.
This is how Ralph maintains continuity across iterations.

## Session History

EOF

cat > .ralph/errors.log << 'EOF'
# Error Log

> Failures detected during iterations. Use to update guardrails.

EOF

cat > .ralph/activity.log << 'EOF'
# Activity Log

> Real-time logging from Ralph iterations.

EOF

echo "0" > .ralph/.iteration

echo "Done: .ralph/ initialized"

# =============================================================================
# CREATE RALPH_TASK.md TEMPLATE
# =============================================================================

if [[ ! -f "RALPH_TASK.md" ]]; then
  echo "Creating RALPH_TASK.md template..."
  cat > RALPH_TASK.md <<'TASKEOF'
---
task: Your task description here
test_command: "npm run test"
---

# Task

Describe what you want to accomplish.

## Success Criteria

1. [ ] First thing to complete
2. [ ] Second thing to complete
3. [ ] Third thing to complete
4. [ ] All tests pass
5. [ ] Build succeeds

## Context

Any additional context the agent should know.

## Constraints

- Technical constraints go here
- Do not modify X
- Use Y approach

---

## Ralph Instructions

1. Work on the next incomplete criterion (marked [ ])
2. Check off completed criteria (change [ ] to [x])
3. Run tests after changes
4. Commit your changes frequently
5. When ALL criteria are [x], output: `<ralph>COMPLETE</ralph>`
6. If stuck on the same issue 3+ times, output: `<ralph>GUTTER</ralph>`
TASKEOF
  echo "Done: Created RALPH_TASK.md template"
else
  echo "RALPH_TASK.md already exists (not overwritten)"
fi

# =============================================================================
# UPDATE .gitignore
# =============================================================================

if [[ -f ".gitignore" ]]; then
  if ! grep -q ".ralph/iteration-" .gitignore 2>/dev/null; then
    echo "" >> .gitignore
    echo "# Ralph iteration logs (can be large)" >> .gitignore
    echo ".ralph/iteration-*.log" >> .gitignore
  fi
else
  cat > .gitignore <<'EOF'
# Ralph iteration logs (can be large)
.ralph/iteration-*.log
EOF
fi
echo "Done: Updated .gitignore"

# =============================================================================
# SUMMARY
# =============================================================================

echo ""
echo "======================================================================="
echo "  Ralph installed!"
echo "======================================================================="
echo ""
echo "Files created:"
echo ""
echo "  scripts/ralph/"
echo "     ralph-loop.sh    - Main loop runner"
echo "     ralph-once.sh    - Single iteration (testing)"
echo "     ralph-common.sh  - Shared utilities"
echo "     init-ralph.sh    - Re-initialize state"
echo ""
echo "  .ralph/              - State files (tracked in git)"
echo "     guardrails.md    - Lessons learned"
echo "     progress.md      - Progress log"
echo "     activity.log     - Session log"
echo "     errors.log       - Failure log"
echo ""
echo "  RALPH_TASK.md        - Your task definition (edit this!)"
echo ""
echo "Next steps:"
echo "  1. Edit RALPH_TASK.md to define your task"
echo "  2. Run: ./scripts/ralph/ralph-loop.sh"
echo ""
echo "Quick commands:"
echo "  ./scripts/ralph/ralph-once.sh     - Test single iteration"
echo "  ./scripts/ralph/ralph-loop.sh -y  - Start without confirmation"
echo "  ./scripts/ralph/ralph-loop.sh -h  - Show all options"
echo ""
echo "Monitor progress:"
echo "  tail -f .ralph/activity.log"
echo ""
echo "Learn more: https://ghuntley.com/ralph/"
echo "======================================================================="
