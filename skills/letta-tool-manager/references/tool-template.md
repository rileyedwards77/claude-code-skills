# Letta Tool Template

## File Structure

Create at `src/bruce/agents/letta/tools/{tool_name}.py`:

```python
"""Tool description."""
from __future__ import annotations
from typing import Any
from bruce.shared.logging import get_logger
from ._registry import get_agent_attached_tools, get_existing_custom_tools

logger = get_logger()
TOOL_NAME = "my_tool_name"

TOOL_SOURCE = '''
def my_tool_name(param: str) -> dict:
    """Tool docstring becomes Letta's tool description.

    Args:
        param: Description of parameter

    Returns:
        dict with result
    """
    return {"result": "value"}
'''

def ensure_attached(client: Any, agent_id: str) -> None:
    """Register and attach tool to agent."""
    existing = get_existing_custom_tools(client)
    current = get_agent_attached_tools(client, agent_id)

    if TOOL_NAME in existing:
        tool_id = existing[TOOL_NAME]
    else:
        try:
            tool = client.tools.create(source_code=TOOL_SOURCE, source_type="python")
            tool_id = tool.id
            logger.info(f"Registered {TOOL_NAME}: {tool_id}")
        except Exception as e:
            logger.warning(f"Failed to register {TOOL_NAME}: {e}")
            return

    if tool_id not in current:
        client.agents.tools.attach(agent_id=agent_id, tool_id=tool_id)
        logger.info(f"Attached {TOOL_NAME} to agent")

def get_environment_variables() -> dict[str, str]:
    """Return env vars needed by tool (empty if none)."""
    return {}
```

## Registration

Update `tools/__init__.py`:

```python
from . import my_tool

def ensure_custom_tools_attached(client: Any, agent_id: str) -> None:
    my_tool.ensure_attached(client, agent_id)

def get_tool_environment_variables() -> dict[str, str]:
    return {**my_tool.get_environment_variables()}
```

## Sandbox Constraints

**Available**: Python stdlib, `requests`, env vars from `get_tool_environment_variables()`

**Not available**: Filesystem, subprocess, custom packages → use HTTP bridge pattern

## Existing Examples

Study these for patterns:
- `brave_search.py` - External API with env var
- `memory_toolkit.py` - HTTP bridge to Letta API (multiple tools in one module)
- `propose_coding_task.py` - HTTP bridge to Bruce API
