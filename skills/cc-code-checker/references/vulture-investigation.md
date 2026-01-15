# Vulture Dead Code Investigation

## Step 1: Verify It's Actually Dead

Check if vulture missed usage:
- Called dynamically (`getattr`, string-based lookup)
- Framework magic (Pydantic validators, FastAPI routes, MCP `@tool` decorators)
- Used in tests vulture doesn't scan
- Model fields used in `model_dump()` serialization

## Step 2: Check Git History

```bash
# What commit introduced it?
git log --oneline -S 'function_name' -- '*.py'

# See the full commit context
git show <commit_hash>

# See all changes to this code over time
git log -p --all -S 'function_name' -- '*.py' | head -100
```

Key questions:
- Was it added as part of an incomplete feature?
- Was the calling code removed in a later commit?
- Is it a leftover from a refactor?

## Step 3: Decide Action

**Remove** if:
- Speculative code that was never used
- Calling code was removed later
- Leftover from completed refactor

**Allowlist** if:
- Framework pattern (add under appropriate category in `config/vulture_allowlist.py`)
- Public API field used in JSON serialization
- Enum member that's part of a contract

**Create backlog task** if:
- Code was part of an incomplete feature that should be finished
- There's a TODO/FIXME referencing it
- The feature is still valuable

## Bruce-Specific False Positives

### Always allowlist:
- `model_config` - Pydantic v2 config
- `@field_validator` / `@computed_field` methods
- FastAPI route handlers (`@router.get/post`)
- MCP tools (`@tool` decorator in sdk_adapters/)
- Click commands (`@click.command()`)
- `__exit__` params: `exc_type`, `exc_val`, `exc_tb`

### Allowlist categories in vulture_allowlist.py:
- Python/Pydantic Framework Patterns
- FastAPI/CLI Framework Patterns
- MCP Server Functions
- Enum Members
- Pydantic Model Fields (by domain: calendar, weather, spotify, etc.)
