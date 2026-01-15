---
name: letta-tool-manager
description: Create and discover Letta agent tools. Use when adding new tools, listing attached tools, checking tool UI categories, or extending Letta's capabilities. Triggers on "create letta tool", "add letta tool", "list letta tools", "what tools does letta have", "check tool categories".
---

# Letta Tool Management

## Discover Tools

```bash
.claude/skills/letta-tool-manager/scripts/list_tools.sh              # tools for bruce-general
.claude/skills/letta-tool-manager/scripts/list_tools.sh --agent music # tools for bruce-music
.claude/skills/letta-tool-manager/scripts/list_tools.sh --all        # all tools + which agents
.claude/skills/letta-tool-manager/scripts/list_tools.sh --list       # list all agents
```

Output includes schema sizes and context usage summary.

## Check UI Categories

Compare tool names against patterns in `src/bruce/web/src/lib/config/tool-categories.ts`.

Tools falling to `default` category need patterns added.

## Create New Tools

**Choose pattern:**
- **Direct tools** - Run in Letta sandbox, use `requests` for external APIs
- **HTTP bridge tools** - Call Bruce/Letta API for local operations (filesystem, memory blocks)

**Steps:**
1. Create `src/bruce/agents/letta/tools/{tool_name}.py` using template
2. Update `tools/__init__.py` to register
3. Add to `scripts/letta/register_tools.py` (if single-tool with `register()` function)
4. Restart backend to register with Letta

See [references/tool-template.md](references/tool-template.md) for boilerplate and examples.

See [references/http-bridge.md](references/http-bridge.md) for Docker networking, Letta API endpoints, and troubleshooting.

## One-Off Registration

```bash
python scripts/letta/register_tools.py
```

## Context Optimisation

**Key insight**: Only `json_schema` goes into LLM context, not Python source code. Schema = function name + docstring + parameters.

**Token estimation**: Schema bytes ÷ 4.26 ≈ tokens

**Reducing context usage:**
1. **Trim docstrings** - Verbose docstrings become verbose schema descriptions
2. **Detach unused tools** - Use `client.agents.tools.detach(agent_id, tool_id)`
3. **Toggle MCP tools** - Available in UI for external_mcp tools

## Updating Tool Schema

Letta caches schema at creation time. To update after changing docstrings:

```python
from letta_client import Letta
client = Letta(base_url='http://localhost:8283')

# Must delete and recreate - update doesn't regenerate schema
client.tools.delete(tool_id='tool-xxx')
client.tools.create(source_code=NEW_SOURCE, source_type='python', description='...')
# Then reattach to agents
```
