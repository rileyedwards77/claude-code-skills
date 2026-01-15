# Letta Database Schema Reference

## Core Tables

### `letta.agents`
Agent configurations and settings.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Agent UUID (e.g., `agent-9b2fabf7-...`) |
| name | varchar | Agent name |
| llm_config | json | LLM configuration (contains `model`, `model_endpoint_type`, etc.) |
| embedding_config | json | Embedding model configuration |
| created_at | timestamp | Creation time |
| system | varchar | System prompt |
| agent_type | varchar | Agent type |

**Note**: Model name is accessed via `llm_config->>'model'`

### `letta.identities`
User/group identities that can be linked to agents.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Identity UUID |
| identifier_key | varchar | Unique key (e.g., `edwards_family`) |
| name | varchar | Display name |
| identity_type | varchar | Type (e.g., `user`) |
| properties | json | Additional properties |

### `letta.block`
Memory blocks - the core of Letta's memory system.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Block UUID |
| label | varchar | Block type: `human`, `persona`, `current_context`, etc. |
| value | varchar | **The actual memory content** |
| description | varchar | Block description |
| limit | integer | Max characters |
| is_template | boolean | Whether this is a template block |
| version | integer | Version number (increments on updates) |
| read_only | boolean | Whether block is read-only |

### `letta.blocks_agents`
Links memory blocks to agents (many-to-many).

| Column | Type | Description |
|--------|------|-------------|
| agent_id | varchar | Agent UUID |
| block_id | varchar | Block UUID |
| block_label | varchar | Block label for quick lookup |

### `letta.messages`
Conversation history per agent.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Message UUID |
| agent_id | varchar | Owning agent |
| role | varchar | `user`, `assistant`, `system`, `tool` |
| text | varchar | Message content |
| model | varchar | Model used for this message |
| created_at | timestamp | When sent |
| tool_calls | json | Tool call data (if assistant) |
| tool_call_id | varchar | Tool call reference (if tool response) |
| content | json | Structured content |
| sequence_id | bigint | Message sequence number |

### `letta.archival_passages`
Long-term archival memory with vector embeddings.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Passage UUID |
| text | varchar | Passage content |
| embedding | vector | Vector embedding for semantic search |
| agent_id | varchar | Owning agent |
| created_at | timestamp | Creation time |

## MCP Integration Tables

### `letta.mcp_server`
Registered MCP servers.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Server UUID |
| server_name | varchar | Server name (e.g., `bruce-calendar`) |
| config | json | Server configuration |

### `letta.mcp_tools`
Tools discovered from MCP servers.

| Column | Type | Description |
|--------|------|-------------|
| id | varchar | Tool UUID |
| name | varchar | Tool name |
| mcp_server_id | varchar | Parent server |
| input_schema | json | Tool input schema |

## Useful Queries

### Find all memory for a specific agent
```sql
SELECT b.label, b.description, b.value, b.version
FROM letta.blocks_agents ba
JOIN letta.block b ON ba.block_id = b.id
WHERE ba.agent_id = 'agent-xxx'
ORDER BY b.label;
```

### Get conversation history
```sql
SELECT role, LEFT(text, 500), created_at
FROM letta.messages
WHERE agent_id = 'agent-xxx'
ORDER BY created_at;
```

### List agents with model info
```sql
SELECT id, name, llm_config->>'model' as model
FROM letta.agents;
```

### Check memory block history
```sql
SELECT bh.*
FROM letta.block_history bh
JOIN letta.block b ON bh.block_id = b.id
WHERE b.label = 'human'
ORDER BY bh.created_at DESC;
```

### List agents with their identities
```sql
SELECT a.id, a.name, i.identifier_key, i.name as identity_name
FROM letta.agents a
JOIN letta.identities_agents ia ON a.id = ia.agent_id
JOIN letta.identities i ON ia.identity_id = i.id;
```
