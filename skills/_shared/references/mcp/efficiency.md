# MCP Context Efficiency Patterns

## Key Insight: tools/list is Upfront

MCP clients call `tools/list` on connect - all tool descriptions and `inputSchema` are sent before any tool is called. Field descriptions in Pydantic models become schema property descriptions the LLM sees immediately.

## output_schema vs Docstring Returns

| Approach | Cost | LLM Knows Returns? |
|----------|------|-------------------|
| `output_schema` | ~200-400 chars/tool | Yes (verbose) |
| Returns in docstring | ~30-50 chars | Yes (concise) |
| Neither | 0 | No |

**Recommendation:** Remove `output_schema`, add Returns to docstring. Pydantic already validates server-side.

```python
# Before
@mcp.tool(output_schema={"type": "object", "properties": {...}})
async def get_events(...):
    """Get calendar events."""

# After
@mcp.tool()
async def get_events(...):
    """Get calendar events. Returns: title, start/end, location, calendar, notes."""
```

## Field Descriptions

Remove when schema already shows it:
```python
# Redundant
action: Literal["get", "add"] = Field(description="Action: 'get' or 'add'")
limit: int = Field(ge=1, le=50, description="Limit (1-50)")

# Clean
action: Literal["get", "add"]
limit: int = Field(default=20, ge=1, le=50)
```

Keep behavioral/format hints:
```python
artist_name: str = Field(description="Artist name (partial match supported)")
spotify_uri: str = Field(description="URI to play. Use spotify_search to find URIs.")
location: str | None = Field(default=None, description="Location (defaults to Leichhardt NSW)")
item_uri: str = Field(description="URI (spotify:track/album/artist/playlist:id)")
```

## MCP Annotation Defaults

Only specify deviations:
- `readOnlyHint`: false (default)
- `destructiveHint`: true (default)
- `idempotentHint`: false (default)
- `openWorldHint`: true (default)

```python
# Before
annotations={"title": "Get Events", "readOnlyHint": True, "destructiveHint": False, "idempotentHint": True, "openWorldHint": True}

# After
annotations={"readOnlyHint": True, "idempotentHint": True}
```

## Tool Descriptions

Include:
- Cross-tool dependencies: `"Use spotify_search first to find URIs."`
- Action-to-behavior for multi-action tools: `"Actions: get (list playlists), get_tracks (tracks from playlist)"`
- Returns for non-obvious responses: `"Returns: title, start/end, location, calendar, notes."`
