---
name: cc-code-checker
description: Run all code quality checks (ruff, pyright, vulture, pytest, bun check, eslint, knip) and fix issues. Use before commits or when asked to check quality. For dead code, investigate git history to determine if it reveals unfinished work that should become a backlog task.
---

# Code Quality Check

## Run All Checks

```bash
# Python backend
uv run ruff check src/bruce/
uv run pyright src/bruce/
uv run vulture src/bruce/ config/vulture_allowlist.py
uv run pytest tests/ -v --ignore=tests/integration

# TypeScript/Svelte frontend
cd src/bruce/web && bun run check
cd src/bruce/web && bun run lint
cd src/bruce/web && bun run knip
```

Fix issues properly - no `# type: ignore`, `# noqa`, or `@ts-ignore` bandaids.

## Integration Tests

After running the checks above, ask the user if they want to run integration tests:

```bash
uv run pytest tests/integration/ -v
```

Integration tests require external services (Letta server, etc.) and take longer to run.

## Report Line Changes

After fixing issues, report the net code change:

```bash
git diff --stat
```

Summarise as: "Net change: +X lines, -Y lines across Z files"

## Dead Code Detection

### Python (vulture)

Dead code needs investigation before removing or allowlisting. See `references/vulture-investigation.md` for the full process.

### TypeScript/Svelte (knip)

Knip finds unused files, exports, and dependencies in the frontend. Config at `src/bruce/web/knip.config.ts`.

**Quick decision:**
1. Framework pattern? → Add to ignoreExports/ignoreDependencies in knip config
2. Speculative/orphaned code? → Remove it
3. Part of incomplete feature? → Create backlog task, then remove or finish

The key insight: dead code often reveals forgotten work that should be tracked.
