# HTTP Bridge Pattern

Tools run inside Letta's Docker sandbox. For operations requiring local resources (filesystem, subprocess, Docker), use HTTP bridge to call APIs on the host.

## Docker Networking

| Target | Hostname | Use Case |
|--------|----------|----------|
| Bruce API | `host.docker.internal:5050` | Delegations, file ops |
| Letta API | `host.docker.internal:8283` | Block creation/deletion |

**Never use `localhost`** - it refers to the container, not the host.

## HTTP Bridge Template

```python
TOOL_SOURCE = '''
def my_bridge_tool(param: str) -> dict:
    import requests
    url = "http://host.docker.internal:5050/api/my-endpoint"
    try:
        resp = requests.post(url, json={"param": param}, timeout=60)
        resp.raise_for_status()
        return resp.json()
    except requests.RequestException as e:
        return {"error": f"API error: {e}"}
'''
```

## Letta API Specifics

### Trailing Slashes Required

Letta API redirects (307) without trailing slashes. Use `requests` for auto-follow:

```python
# Correct
requests.post("http://host.docker.internal:8283/v1/blocks/", json={...})

# Wrong - causes 307 redirect
requests.post("http://host.docker.internal:8283/v1/blocks", json={...})
```

### Common Endpoints

| Operation | Method | Endpoint |
|-----------|--------|----------|
| Create block | POST | `/v1/blocks/` |
| Delete block | DELETE | `/v1/blocks/{block_id}/` |
| Attach block | PATCH | `/v1/agents/{agent_id}/core-memory/blocks/attach/{block_id}/` |
| Detach block | PATCH | `/v1/agents/{agent_id}/core-memory/blocks/detach/{block_id}/` |

## Reading Memory Blocks (from Bruce API, not tool)

When your Bruce API endpoint needs to read Letta memory blocks:

**Use AsyncLetta in async FastAPI endpoints:**
```python
from letta_client import AsyncLetta

async def my_endpoint():
    client = AsyncLetta(base_url="http://localhost:8283")
    try:
        # DON'T use agent.memory.blocks - it's always empty!
        # agent = await client.agents.retrieve(agent_id)
        # agent.memory.blocks  # ← EMPTY

        # DO use agents.blocks.list() - returns paginated results
        blocks_page = await client.agents.blocks.list(agent_id=agent_id)
        async for block in blocks_page:
            if block.label == "observations":
                print(block.value)
    finally:
        await client.close()
```

**Gotcha: Blocks API returns duplicates** - Shared blocks appear multiple times. Dedupe by label:
```python
seen = {}
async for block in blocks_page:
    if block.label not in seen:
        seen[block.label] = block.value
```

## Tool Update Workflow

**Tool source is stored in Letta's database.** Updating the Python file alone won't update the tool.

To update a tool:
1. Delete old registration:
   ```sql
   DELETE FROM letta.tools WHERE name = 'tool_name';
   ```
2. Restart backend or call `ensure_attached()` to re-register

Quick re-registration script:
```python
from letta_client import Letta
from bruce.agents.letta.tools import your_module

client = Letta(base_url='http://localhost:8283')
agent_id = 'agent-...'
your_module.ensure_attached(client, agent_id)
```

## Architecture Decision

See `docs/designs/letta-http-bridge.md` for the full ADR on why HTTP bridge is used instead of `agent_state.memory` methods.
