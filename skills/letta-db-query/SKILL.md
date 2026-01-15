---
name: letta-db-query
description: Query the Letta PostgreSQL database inside the Docker container. Use when you need to inspect Letta agent state, memory blocks, conversation history, identities, or archival passages. Supports listing agents, viewing memory block contents, counting messages, and running arbitrary SQL queries against the Letta database.
---

# Letta Database Query Skill

Query the Letta PostgreSQL database running inside the `letta-server` Docker container.

## Prerequisites

- Docker running with `letta-server` container active
- Container has PostgreSQL at `postgresql://letta:letta@localhost:5432/letta`
- Data persisted at `~/.letta/.persist/pgdata/` on host machine

For persistence architecture and agent lifecycle, see `src/bruce/agents/letta-agent.md`.

## Quick Commands

### List agents
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT id, name, llm_config->>'model' as model FROM letta.agents;"
```

### List identities
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT id, identifier_key, name, identity_type FROM letta.identities;"
```

### View memory blocks for an agent
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT b.label, b.description, LEFT(b.value, 500) as value_preview FROM letta.blocks_agents ba JOIN letta.block b ON ba.block_id = b.id WHERE ba.agent_id = 'AGENT_ID';"
```

### View full memory block content
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT b.label, b.value FROM letta.blocks_agents ba JOIN letta.block b ON ba.block_id = b.id WHERE ba.agent_id = 'AGENT_ID' AND b.label = 'LABEL';"
```

### Count messages per agent
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT agent_id, COUNT(*) as message_count FROM letta.messages GROUP BY agent_id;"
```

### View recent messages
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT role, LEFT(text, 200) as text_preview, created_at FROM letta.messages WHERE agent_id = 'AGENT_ID' ORDER BY created_at DESC LIMIT 10;"
```

### View archival passages
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT id, LEFT(text, 200) as text_preview FROM letta.archival_passages LIMIT 20;"
```

### List all tables
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "\dt letta.*"
```

### Describe a table
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "\d letta.TABLE_NAME"
```

## Using the Query Script

For complex queries, use the provided script:

```bash
.claude/skills/letta-db-query/scripts/letta_query.sh "SELECT * FROM letta.agents LIMIT 5;"
```

Or for formatted output:
```bash
.claude/skills/letta-db-query/scripts/letta_query.sh "SELECT id, name FROM letta.agents;" --expanded
```

## Memory Archaeology

When you need to investigate how memory blocks changed over time or trace the origin of specific content.

### Find memory block ID
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT b.id, b.label FROM letta.blocks_agents ba JOIN letta.block b ON ba.block_id = b.id WHERE ba.agent_id = 'AGENT_ID' AND b.label = 'LABEL';"
```

### Check block_history table (may be empty)
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT sequence_number, created_at, LEFT(value, 300) as value_preview FROM letta.block_history WHERE block_id = 'BLOCK_ID' ORDER BY sequence_number;"
```

Note: As of Jan 2026, `block_history` table exists but Letta wasn't populating it.

### Trace memory changes via tool_calls (primary method)
Memory updates are recorded in the `tool_calls` JSON column of messages. Search for `memory_replace`, `memory_append`, `core_memory_replace`, `core_memory_append`:
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT created_at, tool_calls::text FROM letta.messages WHERE agent_id = 'AGENT_ID' AND tool_calls::text ILIKE '%memory%' AND tool_calls::text ILIKE '%SEARCH_TERM%' ORDER BY created_at DESC LIMIT 10;"
```

### Get conversation context around a timestamp
```bash
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT created_at, role, content::text FROM letta.messages WHERE agent_id = 'AGENT_ID' AND created_at BETWEEN 'TIMESTAMP_START' AND 'TIMESTAMP_END' AND role IN ('user', 'assistant') ORDER BY created_at;"
```

Note: Message content is in the `content` JSON column (not `text`). Format: `[{"type": "text", "text": "..."}, {"type": "reasoning", ...}]`

### Search archival passages
```bash
# Search by content
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT id, LEFT(text, 500) as text_preview, created_at FROM letta.archival_passages WHERE text ILIKE '%SEARCH_TERM%' ORDER BY created_at;"

# Find passages created in a time window
docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" -c "SELECT id, LEFT(text, 400) as text_preview, created_at FROM letta.archival_passages WHERE created_at BETWEEN 'START' AND 'END' ORDER BY created_at;"
```

## Key Tables Reference

See `references/schema.md` for complete table documentation.

| Table | Purpose |
|-------|---------|
| `agents` | Agent configurations (id, name, llm_config JSON) |
| `identities` | User/group identities linked to agents |
| `block` | Memory block definitions and **values** |
| `blocks_agents` | Links blocks to agents |
| `block_history` | Block version history (exists but may be empty) |
| `messages` | Conversation history (content JSON, tool_calls JSON) |
| `archival_passages` | Long-term archival memory with embeddings |
| `mcp_server` | Registered MCP servers |
| `mcp_tools` | Tools from MCP servers |
