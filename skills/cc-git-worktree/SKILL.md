---
name: cc-git-worktree
description: Guide for parallel development using git worktrees with Claude Code. Use when user wants to work on multiple branches simultaneously, needs to do parallel work without conflicts, or mentions "worktree". Helps create worktrees and explains the session workflow.
---

# Git Worktree Workflow

Worktrees let you work on multiple branches in parallel. Each worktree is a separate directory with its own Claude Code session.

## Creating a Worktree

```bash
git worktree add ../project-feature -b feature-branch
```

This creates `../project-feature` on branch `feature-branch`.

## Session Workflow

**Key insight**: Start Claude FROM the worktree directory. Don't try to cd mid-session.

1. Create worktree (Claude can do this)
2. User quits current session: `/exit` or Ctrl+C
3. User starts Claude in worktree:
   ```bash
   claude --cwd ../project-feature
   # or
   cd ../project-feature && claude
   ```
4. Name the session for easy resumption:
   ```
   /rename feature-work
   ```

## Returning to Main

```bash
claude                          # back to main project
claude --resume feature-work    # resume worktree session
```

## Cleanup After Merge

From main directory:
```bash
git merge feature-branch
git worktree remove ../project-feature
git branch -d feature-branch
```

## Quick Reference

| Task | Command |
|------|---------|
| Create worktree | `git worktree add ../dir -b branch` |
| List worktrees | `git worktree list` |
| Remove worktree | `git worktree remove ../dir` |
| Start session there | `claude --cwd ../dir` |
| Name session | `/rename name` |
| Resume session | `claude --resume name` |

## Why This Workflow?

The shell resets after each command (security feature). Fighting this mid-session is painful. Starting Claude in the right directory avoids the issue entirely.
