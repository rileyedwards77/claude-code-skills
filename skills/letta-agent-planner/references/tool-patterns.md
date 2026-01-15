# Common Tool Configurations

## Memory-Only Agents

Focus on internal state management:

**Tools:**
- `memory_insert` - Append to memory blocks
- `memory_replace` - Edit specific content
- `memory_rethink` - Rewrite entire blocks

**Best for:**
- Personal assistants
- Note-taking applications
- Context management

## File System Agents

Auto-attached when folders are connected:

**Tools:**
- `read_file`
- `write_file`
- `list_files`
- `grep`
- `search_files`

**Best for:**
- Code analysis
- Document workflows
- File management

## Database Agents

Combine memory tools with custom database operations:

**Tools:**
- Memory tools (core)
- `query_database`
- `update_record`

**Best for:**
- Data analysis
- Reporting tasks
- Record management

## Multi-Agent Systems

Supervisor agents coordinate with worker agents:

**Note:** A2A messaging has known issues in v1 (as of November 2025)

**Pattern:**
- Supervisor manages state
- Workers report via messaging
- Clear ownership boundaries

## Tool Rules

Use rule-based sequences rather than rigid workflows:

```python
# Example: Agent must search before answering
tool_rules = [
    TerminalToolRule(tool_name="send_message"),
    InitToolRule(tool_name="search_knowledge"),
]
```

## Custom Tool Requirements

**Critical:** ALL imports must be INSIDE function body

```python
# Correct
def my_tool(param: str) -> str:
    import requests  # Import inside function
    return requests.get(url).text

# Incorrect - will fail in sandbox
import requests  # Top-level import breaks sandboxing

def my_tool(param: str) -> str:
    return requests.get(url).text
```

Use `BaseTool` from `letta_client.client` rather than direct `letta` imports.

## Bruce Configuration

Bruce's Letta agent uses:
- **Memory tools**: `memory_insert`, `memory_replace`, `memory_rethink`
- **MCP tools**: Calendar integration for family scheduling

See `src/bruce/agents/letta.py` for tool registration.
