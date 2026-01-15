---
name: cc-task-workflow
description: Run full post-implementation review workflow (implementation report, design consistency, code quality, doc review). Use after completing a task to capture learnings, check consistency, run quality checks, and review affected documentation.
---

# Task Review

## Usage

```
/cc-task-workflow              # Interactive mode (default) - pauses for clarification
/cc-task-workflow -q           # Quiet/non-interactive mode - runs to completion
/cc-task-workflow --no-interactive  # Same as -q
```

## Modes

### Interactive Mode (default)
- Pauses for engineer input after each step
- Asks follow-up questions (shortcuts to fix, skills to create, ADRs to write)
- Best for: manual review sessions with engineer present

### Non-Interactive Mode (`-q` or `--no-interactive`)
- Runs all steps to completion without stopping to ask questions
- Makes own judgement about what to action (fix shortcuts, create skills, write ADRs)
- Uses conservative criteria: only action items that clearly meet the bar
- Best for: ralph loop automation, unattended post-task workflows

**Important**: When `-q` is passed, tell sub-skills to run in non-interactive mode by including `(non-interactive)` in your context when invoking them.

## CRITICAL: You MUST Use the Skill Tool

**DO NOT** summarize or paraphrase what sub-skills do.
**DO NOT** try to do the skill's job yourself.
**YOU MUST** invoke each skill using the Skill tool.

Each sub-skill has detailed instructions, follow-up questions, and specific formats. If you skip the invocation, you WILL miss critical steps.

## Workflow

### Step 1: Identify Changed Files

```bash
git diff --name-only HEAD~1
# Or for uncommitted changes:
git diff --name-only
git diff --name-only --cached
```

Note the changed directories - you'll need them for cc-doc-checker.

### Step 2: Implementation Report

**Use the Skill tool now:**
```
Skill tool: skill="cc-impl-report"
# If non-interactive mode: skill="cc-impl-report", args="-q"
```

**Interactive mode (default):**
- Present findings about what you learned
- Ask 3 follow-up questions requiring engineer input
- Potentially create quick fixes, skills, or ADRs based on answers
- **DO NOT proceed to Step 3 until the engineer has answered all follow-up questions.**

**Non-interactive mode (`-q`):**
- Present findings report
- Make own judgement on follow-up items (fix high-risk shortcuts, create clearly valuable skills, write significant ADRs)
- Proceed to Step 3 without asking

### Step 3: Design Consistency

**Use the Skill tool now:**
```
Skill tool: skill="cc-consistency-checker"
```

This skill reads existing code to compare patterns. Let it run completely.

### Step 4: Code Quality

**Use the Skill tool now:**
```
Skill tool: skill="cc-code-checker"
```

Fix all issues found before proceeding.

### Step 5: Doc Review

Using the directories identified in Step 1, review affected documentation.

**Use the Skill tool now:**
```
Skill tool: skill="cc-doc-checker"
```

This skill requires reading parent/sibling/child READMEs for hierarchy validation.

## Summary (Only After ALL Skills Complete)

| Step | Status | Key Finding |
|------|--------|-------------|
| Implementation Report | Done | [Main learning] |
| Design Consistency | Done | [Pattern assessment] |
| Code Quality | Done | [Issues fixed] |
| Doc Review | Done | [Docs reviewed] |

**Actions Taken:** [What was fixed]
**Outstanding:** [Anything deferred]

## When to Activate
- After completing implementation work
- "review the task", "run task review"
- Before committing significant changes
