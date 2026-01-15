# Ralph Wiggum for OpenCode

> "That's the beauty of Ralph - the technique is deterministically bad in an undeterministic world."

**Ralph Wiggum** is an autonomous coding loop methodology by [Geoffrey Huntley](https://ghuntley.com/ralph/). This is an **OpenCode port** - run AI agents in a loop that persists state to files and git, not LLM context.

## The Core Insight

LLM context is like memory allocation without `free()`. Once tokens are consumed, they're gone. Ralph solves this by:

1. **State in files** - Progress, guardrails, and errors live in `.ralph/`
2. **State in git** - Every agent commits frequently; git IS the memory
3. **Context rotation** - Fresh agents pick up from the last commit
4. **Learning from failure** - Guardrails prevent repeated mistakes

## Quick Start

### Install

```bash
curl -fsSL https://raw.githubusercontent.com/kevanantha/ralph-opencode/main/install.sh | bash
```

### Define Your Task

Edit `RALPH_TASK.md`:

```markdown
---
task: Add user authentication
test_command: "bun run test"
---

# Task

Implement user authentication with email/password.

## Success Criteria

1. [ ] Create auth schema in database
2. [ ] Implement signup endpoint
3. [ ] Implement login endpoint
4. [ ] Add session management
5. [ ] All tests pass
6. [ ] Build succeeds
```

### Run

```bash
./scripts/ralph/ralph-loop.sh
```

That's it. Ralph will work through each criterion until all are checked.

## CLI Reference

```bash
# Basic usage
./scripts/ralph/ralph-loop.sh                     # Interactive mode
./scripts/ralph/ralph-loop.sh -y                  # Skip confirmation

# Iterations
./scripts/ralph/ralph-loop.sh -n 50               # Max 50 iterations
./scripts/ralph/ralph-loop.sh -n 100 -y           # 100 iterations, no prompt

# Models
./scripts/ralph/ralph-loop.sh -m opencode/claude-sonnet-4
./scripts/ralph/ralph-loop.sh -m opencode/gpt-5

# Branch & PR workflow
./scripts/ralph/ralph-loop.sh --branch feature/auth --pr -y

# Single iteration (testing)
./scripts/ralph/ralph-once.sh
```

### Flags

| Flag | Description |
|------|-------------|
| `-n, --iterations N` | Maximum iterations (default: 20) |
| `-m, --model MODEL` | Model to use (default: `opencode/glm-4.7-free`) |
| `--branch NAME` | Create and work on a new branch |
| `--pr` | Open PR when complete (requires `--branch`) |
| `-y, --yes` | Skip confirmation prompt |
| `-h, --help` | Show help |

### Environment Variables

```bash
export RALPH_MODEL="opencode/claude-sonnet-4"  # Override default model
export MAX_ITERATIONS=100                       # Override default iterations
```

## Available Models

| Model | Description |
|-------|-------------|
| `opencode/glm-4.7-free` | Free GLM model (default) |
| `opencode/kimi-k2` | Kimi K2 |
| `opencode/claude-sonnet-4` | Claude Sonnet 4 |
| `opencode/gpt-5` | GPT-5 |

Run `opencode models` to see all available models.

## How Ralph Works

```
+---------------------------------------------------------------------------+
|                         RALPH LOOP                                         |
+---------------------------------------------------------------------------+
        |
        v
+-------------------+     +------------------------------------------+
|  Iteration 1      |     |  .ralph/                                 |
|  (Fresh Context)  |---->|  +-- guardrails.md  <- lessons learned   |
|                   |     |  +-- progress.md    <- what's done       |
|  Reads state,     |     |  +-- errors.log     <- failure history   |
|  works on task,   |     |  +-- activity.log   <- session log       |
|  commits changes  |     |                                          |
+-------------------+     |  RALPH_TASK.md                           |
        |                 |  +-- [ ] criteria 1                      |
        |                 |      [x] criteria 2  <- agent checks     |
        v                 |      [ ] criteria 3                      |
+-------------------+     +------------------------------------------+
|  Iteration 2      |                      |
|  (Fresh Context)  |<---------------------+
|                   |     
|  Reads state,     |     State persists across iterations!
|  continues work,  |     Git commits ARE the memory.
|  commits changes  |     
+-------------------+     
        |
        v
       ...
        |
        v
+-------------------+
|  All [x] checked  |
|  ---------------  |
|  COMPLETE!        |
+-------------------+
```

## File Structure

After installation:

```
your-project/
+-- scripts/ralph/
|   +-- ralph-loop.sh     # Main loop runner
|   +-- ralph-once.sh     # Single iteration (testing)
|   +-- ralph-common.sh   # Shared utilities
|   +-- init-ralph.sh     # Re-initialize state
+-- .ralph/
|   +-- guardrails.md     # Lessons learned (tracked in git)
|   +-- progress.md       # Progress log (tracked in git)
|   +-- errors.log        # Failure log (tracked in git)
|   +-- activity.log      # Session log (tracked in git)
|   +-- iteration-*.log   # Full logs (gitignored)
+-- RALPH_TASK.md         # Your task definition
```

## Writing Good Tasks

### Task File Format

```markdown
---
task: Brief description
test_command: "npm run test"
---

# Task

Detailed description of what you want to accomplish.

## Success Criteria

1. [ ] Specific, verifiable criterion
2. [ ] Another criterion
3. [ ] All tests pass
4. [ ] Build succeeds

## Context

Additional context the agent should know.

## Constraints

- Do not modify X
- Use Y approach
```

### Tips for Success

1. **Be specific** - Vague criteria lead to vague work
2. **Make criteria verifiable** - "Add tests" is vague; "Add tests for auth endpoints" is better
3. **Include test/build criteria** - Always end with "All tests pass" and "Build succeeds"
4. **Add constraints** - Tell the agent what NOT to do
5. **Start small** - 3-5 criteria per task; chain multiple tasks for big features

## Guardrails (Signs)

Ralph learns from failure through "Signs" - rules added to `.ralph/guardrails.md`:

```markdown
### Sign: Check for Existing Files
- **Trigger**: Before creating a new file
- **Instruction**: First check if a similar file exists that should be modified instead
- **Added after**: Iteration 3 - Agent created duplicate config file

### Sign: Run Migrations Before Tests
- **Trigger**: After modifying database schema
- **Instruction**: Run migrations before running tests
- **Added after**: Iteration 7 - Tests failed due to schema mismatch
```

Signs are read by every new agent iteration, preventing repeated mistakes.

## Signals

The agent can output special signals:

| Signal | Meaning | Effect |
|--------|---------|--------|
| `<ralph>COMPLETE</ralph>` | All criteria satisfied | Loop exits successfully |
| `<ralph>GUTTER</ralph>` | Stuck on same issue 3+ times | Loop exits, human intervention needed |

## Monitoring

Watch progress in real-time:

```bash
# Activity log (high-level)
tail -f .ralph/activity.log

# Current iteration output
tail -f .ralph/iteration-*.log

# Check progress
cat RALPH_TASK.md | grep -E '\[(x| )\]'
```

## Scripted Workflows

### CI/CD Integration

```bash
# In your CI pipeline
./scripts/ralph/ralph-loop.sh \
  --branch "ralph/fix-$ISSUE_NUMBER" \
  --pr \
  -n 30 \
  -y

# Exit code 0 = success, 1 = failed/stuck
```

### Overnight Tasks

```bash
# Start a big task, go to bed
./scripts/ralph/ralph-loop.sh -n 100 -y 2>&1 | tee ralph-$(date +%Y%m%d).log
```

## Troubleshooting

### "opencode CLI not found"

Install OpenCode:
```bash
go install github.com/anomalyco/opencode@latest
# Or see: https://opencode.ai/docs/installation
```

### "No RALPH_TASK.md found"

Create your task file:
```bash
./scripts/ralph/init-ralph.sh
# Then edit RALPH_TASK.md
```

### Agent keeps making the same mistake

Add a guardrail to `.ralph/guardrails.md`:
```markdown
### Sign: [Descriptive Name]
- **Trigger**: When this situation occurs
- **Instruction**: What to do instead
- **Added after**: What happened
```

### Agent signaled GUTTER

The agent is stuck. Check:
1. `.ralph/errors.log` - What's failing?
2. `.ralph/progress.md` - What was it trying to do?
3. Fix the blocking issue manually, then restart

### Task marked complete but criteria remain

The agent may have signaled completion prematurely. Ralph will continue iterating until the actual checkboxes are all `[x]`.

## Philosophy

Ralph treats LLM context like memory in programming - you can allocate (prompt) but you can't free (context only grows). Eventually you hit the limit.

The solution: **externalize state**.

- Progress -> `.ralph/progress.md`
- Lessons -> `.ralph/guardrails.md`
- Errors -> `.ralph/errors.log`
- Code changes -> git commits

When context fills up, rotate to a fresh agent. It reads the state files, checks out the latest commit, and continues. No context lost.

This is why Ralph agents commit obsessively. **Git commits ARE the memory.**

## Credits

- **Methodology**: [Geoffrey Huntley](https://ghuntley.com/ralph/)
- **OpenCode Port**: This repository
- **OpenCode**: [Anomaly](https://opencode.ai)

## License

MIT
