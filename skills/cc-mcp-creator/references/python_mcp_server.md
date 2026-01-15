# Python MCP Server Quick Reference

**Full SDK documentation**: Fetch via WebFetch from:
`https://raw.githubusercontent.com/modelcontextprotocol/python-sdk/main/README.md`

## Essential Pattern

```python
from mcp.server.fastmcp import FastMCP
from pydantic import BaseModel, Field, ConfigDict

mcp = FastMCP("service_mcp")  # Format: {service}_mcp

class SearchInput(BaseModel):
    model_config = ConfigDict(str_strip_whitespace=True, extra='forbid')

    query: str = Field(..., min_length=1, description="Partial match supported")  # Behavioral hint
    limit: int = Field(default=20, ge=1, le=100)  # No description needed - constraints are clear

@mcp.tool(
    name="service_search",
    annotations={"readOnlyHint": True, "idempotentHint": True}  # Only deviations from defaults
)
async def service_search(params: SearchInput) -> str:
    """Search items by name. Returns: id, name, created_at."""
    pass

if __name__ == "__main__":
    mcp.run()
```

See [efficiency.md](../_shared/references/mcp/efficiency.md) for detailed patterns.

## Key Conventions

- **Server naming**: `{service}_mcp` (lowercase with underscores)
- **Tool naming**: `service_action` (snake_case, include service prefix)
- **Input validation**: Use Pydantic models with Field constraints
- **Async**: All network operations must use async/await
- **Error handling**: Return clear, actionable error messages

## Pydantic v2 Notes

```python
from pydantic import field_validator

class SearchInput(BaseModel):
    query: str = Field(..., min_length=1)

    @field_validator('query')
    @classmethod
    def clean_query(cls, v: str) -> str:
        return v.strip().lower()

# Other v2 changes:
# - model_config = ConfigDict(...) not class Config
# - model_dump() not dict()
```

## Structured Returns

Return Pydantic models for type safety (FastMCP serializes automatically):

```python
class PlaybackResult(BaseModel):
    success: bool
    track: str | None = None
    error: str | None = None

@mcp.tool(name="spotify_playback")
async def spotify_playback(request: PlaybackRequest) -> PlaybackResult:
    """Control playback. Returns: success, track, error."""
    return PlaybackResult(success=True, track="Song Name")
```

## Error Handling Pattern

```python
import httpx

def handle_error(e: Exception) -> str:
    if isinstance(e, httpx.HTTPStatusError):
        status = e.response.status_code
        if status == 404: return "Error: Resource not found"
        if status == 403: return "Error: Permission denied"
        if status == 429: return "Error: Rate limit exceeded"
    return f"Error: {type(e).__name__}"
```

## FastMCP Context (for long operations)

```python
from mcp.server.fastmcp import FastMCP, Context

@mcp.tool()
async def long_operation(query: str, ctx: Context) -> str:
    await ctx.report_progress(0.5, "Processing...")
    await ctx.log_info("Query", {"q": query})
    return result
```

## Lifespan (for DB/config)

```python
from contextlib import asynccontextmanager

@asynccontextmanager
async def app_lifespan():
    db = await connect_db()
    yield {"db": db}
    await db.close()

mcp = FastMCP("service_mcp", lifespan=app_lifespan)
```

## Code Composability

Extract shared API logic - never duplicate httpx patterns across tools:

```python
async def _api_request(endpoint: str) -> dict:
    async with httpx.AsyncClient() as client:
        r = await client.get(f"{API_URL}/{endpoint}")
        r.raise_for_status()
        return r.json()
```

## Quality Checklist

Before finalising (see [efficiency.md](../_shared/references/mcp/efficiency.md) for details):
- [ ] Concise docstrings with Returns (not verbose Args sections)
- [ ] Field descriptions only for behavioral hints
- [ ] Annotations: only deviations from defaults
- [ ] Common logic extracted into shared functions
- [ ] Async patterns used for all I/O
