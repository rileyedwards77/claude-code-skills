# Letta Tool Template

## File Structure

Create a tool module (e.g., `tools/{tool_name}.py`):

```python
"""Tool description."""
from __future__ import annotations
from typing import Any
import logging

logger = logging.getLogger(__name__)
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

def ensure_attached(client: Any, agent_id: str, existing_tools: dict = None, agent_tools: set = None) -> None:
    """Register and attach tool to agent.

    Args:
        client: Letta client instance
        agent_id: Agent to attach tool to
        existing_tools: Optional dict of {tool_name: tool_id} for all registered tools
        agent_tools: Optional set of tool_ids already attached to agent
    """
    # Get existing tools if not provided (you may want to cache these)
    if existing_tools is None:
        existing_tools = {t.name: t.id for t in client.tools.list()}
    if agent_tools is None:
        agent_tools = {t.id for t in client.agents.tools.list(agent_id=agent_id)}

    if TOOL_NAME in existing_tools:
        tool_id = existing_tools[TOOL_NAME]
    else:
        try:
            tool = client.tools.create(source_code=TOOL_SOURCE, source_type="python")
            tool_id = tool.id
            logger.info(f"Registered {TOOL_NAME}: {tool_id}")
        except Exception as e:
            logger.warning(f"Failed to register {TOOL_NAME}: {e}")
            return

    if tool_id not in agent_tools:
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

## Common Patterns

**External API tool:**
- Use `requests` to call external APIs
- Store API keys in environment variables via `get_environment_variables()`

**HTTP bridge tool (for local operations):**
- Call your backend API at `http://host.docker.internal:PORT`
- See `references/http-bridge.md` for networking details

**Multiple tools in one module:**
- Define multiple `TOOL_SOURCE` strings
- Create multiple `ensure_attached` functions or a single one that handles all
