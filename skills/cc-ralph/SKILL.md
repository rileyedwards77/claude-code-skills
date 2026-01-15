---
name: cc-ralph
description: Run iterative Ralph Wiggum loop with safe defaults (max 10 iterations, prompted for completion promise). Use for any task needing iterative self-correction - "ralph this", "run with ralph", "ralph loop". Wraps the plugin with sensible defaults to prevent infinite loops.
---

# Ralph

Execute any task using Ralph Wiggum's iterative loop with safe defaults.

**Why use this instead of `ralph-wiggum:ralph-loop`?**
- Safe defaults: max 10 iterations, default `TASK COMPLETE` promise
- Built-in task review: prompt includes `/cc-task-workflow -q` at the end
- Structured workflow with sensible defaults

## Usage

```
/ralph <TASK_ID or DESCRIPTION> [--promise "CUSTOM PROMISE"] [--max-iterations N]
```

Examples:
- `/ralph 183` - Run backlog task (uses default promise)
- `/ralph Fix the auth bug` - Ad-hoc task (uses default promise)
- `/ralph 183 --promise "AUTH COMPLETE"` - Custom promise
- `/ralph Refactor caching --max-iterations 5` - Override iteration limit

## Workflow

### Step 1: Understand the Task

If task ID provided, fetch from backlog:
```
mcp__backlog__task_view(id: TASK_ID)
```

Otherwise, use the description provided.

### Step 2: Confirm Promise (Optional)

**Default promise**: `TASK COMPLETE` - works for most tasks.

If you think a task-specific promise would be better, suggest one:

> I suggest this completion promise: **`{SUGGESTED_PROMISE}`**
>
> Want to use this, or stick with the default `TASK COMPLETE`?

**Only suggest a custom promise if:**
- The task has specific success criteria worth naming
- A generic "TASK COMPLETE" wouldn't capture completion well

**If suggesting, verify:**
- Does the promise cover ALL parts of the task?
- If the task has "then", "and", "also" - does the promise include those?

If user provides `--promise`, use that instead. Otherwise, use `TASK COMPLETE`.

### Step 3: Execute Ralph Loop

Run with the structured prompt:

```bash
/ralph-wiggum:ralph-loop "{PROMPT}" --max-iterations {MAX} --completion-promise "{PROMISE}"
```

Where `{PROMPT}` is:

```
## Task
{task description}

At the end, run /cc-task-workflow -q to review the implementation and address any shortcuts or concerns identified.

## Success Criteria
- Task requirements fully implemented
- Code quality checks pass (if code changes)
- Task review completed and concerns addressed

## Completion
When ALL success criteria are met, output:
<promise>{PROMISE}</promise>

## If Blocked (After 7+ Iterations Without Progress)
If you cannot make meaningful progress:
1. Document what's blocking
2. List approaches already attempted
3. Suggest what would unblock
4. Continue attempting unless fundamentally blocked

Do NOT output the promise unless the task is genuinely complete.
```

### Step 4: Post-Completion

After the loop completes:
1. If completed via promise: Summarise what was achieved
2. If stopped via max iterations: Report progress made and what remains

## Parameters

| Parameter | Required | Default | Description |
|-----------|----------|---------|-------------|
| TASK | Yes | - | Backlog task ID or description |
| --promise | No | `TASK COMPLETE` | Custom completion promise |
| --max-iterations | No | 10 | Override default iteration limit |

## Completion Promise Best Practices

**Default `TASK COMPLETE` works for most tasks** - the prompt template defines what "complete" means (including task review).

**Custom promises** are useful when the task has specific, nameable success criteria:
- `MIGRATION COMPLETE AND TESTED`
- `AUTH TESTS PASSING`
- `BUG 42 FIXED`

**If using a custom promise for multi-part tasks**, ensure it covers all parts:
- "Fix bug then run tests" → `BUG FIXED AND TESTS PASSING`
- "Refactor X and update docs" → `X REFACTORED WITH DOCS UPDATED`
