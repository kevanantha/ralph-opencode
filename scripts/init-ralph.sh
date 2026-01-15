#!/bin/bash
# Ralph Wiggum: Initialize Ralph in a project (OpenCode Port)
#
# Sets up Ralph tracking files and creates RALPH_TASK.md template.
#
# Usage:
#   ./init-ralph.sh              # Initialize in current directory
#   ./init-ralph.sh /path/to/project

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

WORKSPACE="${1:-.}"
if [[ "$WORKSPACE" != "." ]]; then
  WORKSPACE="$(cd "$WORKSPACE" && pwd)"
else
  WORKSPACE="$(pwd)"
fi

echo "═══════════════════════════════════════════════════════════════════"
echo "🐛 Ralph Wiggum Initialization (OpenCode)"
echo "═══════════════════════════════════════════════════════════════════"
echo ""

# Check if we're in a git repo
if ! git -C "$WORKSPACE" rev-parse --git-dir > /dev/null 2>&1; then
  echo "⚠️  Warning: Not in a git repository."
  echo "   Ralph works best with git for state persistence."
  echo ""
  read -p "Continue anyway? [y/N] " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
  fi
fi

# Check for opencode CLI
if ! command -v opencode &> /dev/null; then
  echo "⚠️  Warning: opencode CLI not found."
  echo "   You'll need to install opencode to use Ralph."
  echo ""
fi

# Create directories
mkdir -p "$WORKSPACE/.ralph"

# =============================================================================
# CREATE RALPH_TASK.md IF NOT EXISTS
# =============================================================================

if [[ ! -f "$WORKSPACE/RALPH_TASK.md" ]]; then
  echo "📝 Creating RALPH_TASK.md template..."
  cat > "$WORKSPACE/RALPH_TASK.md" << 'EOF'
---
task: Your task description here
test_command: "bun run check-types && bun run build"
---

# Task

Describe what you want to accomplish.

## Success Criteria

1. [ ] First thing to complete
2. [ ] Second thing to complete
3. [ ] Third thing to complete
4. [ ] All tests pass: `bun run check-types`
5. [ ] Build succeeds: `bun run build`

## Context

Any additional context the agent should know.

## Constraints

- Technical constraints go here
- Do not modify X
- Use Y approach
EOF
  echo "   ✓ Created RALPH_TASK.md - edit it to define your task"
else
  echo "✓ RALPH_TASK.md already exists"
fi

# =============================================================================
# INITIALIZE STATE FILES
# =============================================================================

echo "📁 Initializing .ralph/ directory..."

cat > "$WORKSPACE/.ralph/guardrails.md" << 'EOF'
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

cat > "$WORKSPACE/.ralph/progress.md" << 'EOF'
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

cat > "$WORKSPACE/.ralph/errors.log" << 'EOF'
# Error Log

> Failures detected during iterations. Use to update guardrails.

EOF

cat > "$WORKSPACE/.ralph/activity.log" << 'EOF'
# Activity Log

> Real-time logging from Ralph iterations.

EOF

echo "0" > "$WORKSPACE/.ralph/.iteration"

# =============================================================================
# UPDATE .gitignore
# =============================================================================

if [[ -f "$WORKSPACE/.gitignore" ]]; then
  if ! grep -q ".ralph/iteration-" "$WORKSPACE/.gitignore" 2>/dev/null; then
    echo "" >> "$WORKSPACE/.gitignore"
    echo "# Ralph iteration logs (can be large)" >> "$WORKSPACE/.gitignore"
    echo ".ralph/iteration-*.log" >> "$WORKSPACE/.gitignore"
  fi
  echo "✓ Updated .gitignore"
fi

# =============================================================================
# SUMMARY
# =============================================================================

echo ""
echo "═══════════════════════════════════════════════════════════════════"
echo "✅ Ralph initialized!"
echo "═══════════════════════════════════════════════════════════════════"
echo ""
echo "Files created:"
echo "  • RALPH_TASK.md           - Define your task here"
echo "  • .ralph/guardrails.md    - Lessons learned (agent updates this)"
echo "  • .ralph/progress.md      - Progress log (agent updates this)"
echo "  • .ralph/activity.log     - Session log"
echo "  • .ralph/errors.log       - Failure log"
echo ""
echo "Next steps:"
echo "  1. Edit RALPH_TASK.md to define your task and criteria"
echo "  2. Run: ./scripts/ralph/ralph-loop.sh"
echo ""
echo "Tips:"
echo "  • Test with single iteration first: ./scripts/ralph/ralph-once.sh"
echo "  • Monitor progress: tail -f .ralph/activity.log"
echo "  • Change model: ./scripts/ralph/ralph-loop.sh -m opencode/gpt-5"
echo ""
echo "Learn more: https://ghuntley.com/ralph/"
echo "═══════════════════════════════════════════════════════════════════"
