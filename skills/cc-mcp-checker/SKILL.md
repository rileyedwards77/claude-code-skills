---
name: cc-mcp-checker
description: Review MCP servers for context efficiency and best practices. Use when auditing MCP tool definitions, optimising schema size, or reviewing tool descriptions. Triggers on "review mcp", "mcp audit", "optimize mcp tools", "mcp context efficiency".
---

# MCP Review

Audit MCP servers for context efficiency while preserving LLM usability.

## Prerequisites

Load the cc-mcp-creator skill first for core MCP best practices:

```
Skill tool: skill="cc-mcp-creator"
```

Then read [efficiency.md](../_shared/references/mcp/efficiency.md) for context optimisation patterns.

## Review Checklist

For each MCP server, check:

### 1. Tool Descriptions
- [ ] Concise but includes behavioral guidance
- [ ] Mentions cross-tool dependencies ("Use X first to find URIs")
- [ ] Includes Returns info for non-obvious responses

### 2. Input Schema (Pydantic Request Models)
- [ ] No descriptions repeating what schema shows (enum values, constraints)
- [ ] Keep useful behavioral hints:
  - "Partial match supported" - tells LLM fuzzy matching works
  - "Omit for all-time" - explains behavior when field is absent
  - "Name or postcode" - tells LLM what formats are accepted
  - "Filter by X" - clarifies what the filter targets
- [ ] Remove class-level docstrings (redundant with tool description)

### 3. Output Schema
- [ ] Remove `output_schema` definitions (Pydantic validates server-side)
- [ ] Add Returns to tool docstring instead (more concise)

### 4. Annotations
- [ ] Keep only meaningful deviations from defaults
- [ ] `readOnlyHint: True` - keep for read operations
- [ ] `destructiveHint: True` - keep for delete/modify operations
- [ ] Remove `title`, `openWorldHint: True`, `destructiveHint: False` (defaults)

### 5. File Organisation
- [ ] Schema file named `schemas.py` (not `analysis_schemas.py` etc.)
- [ ] Request and response models in same file

### 6. SDK Adapters (src/bruce/mcp/sdk_adapters/)
- [ ] SDK adapter exists and mirrors MCP server tools
- [ ] Inline `input_schema` dicts have same optimisations as Pydantic models
- [ ] Tool names match between MCP server and SDK adapter
- [ ] Bug fixes applied to both (e.g., column name corrections)

**Note:** SDK adapters use inline JSON schemas, not Pydantic models. Apply same description trimming principles:
```python
# Before
"start_date": {"type": "string", "format": "date-time", "description": "Start date/time (ISO 8601)"}

# After - format already shows it's date-time
"start_date": {"type": "string", "format": "date-time"}
```

## Quick Fixes

**Too verbose:**
```python
# Before
action: Literal["get", "add"] = Field(description="Action: 'get' or 'add'")

# After
action: Literal["get", "add"]
```

**Missing Returns:**
```python
# Before
"""Get calendar events in a date range."""

# After
"""Get calendar events in a date range. Returns: title, start/end, location, calendar, notes."""
```

**Redundant output_schema:**
```python
# Remove entirely - Pydantic validates, docstring describes returns
output_schema={...}
```

## Measuring Impact

After changes, compare schema sizes:

```python
import json
from pydantic import BaseModel

def schema_size(model: type[BaseModel]) -> int:
    return len(json.dumps(model.model_json_schema()))

# Compare before/after
print(f"Before: {before_size} chars, After: {after_size} chars")
print(f"Reduction: {(before_size - after_size) / before_size * 100:.0f}%")
```
