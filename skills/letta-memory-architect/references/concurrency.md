# Memory Concurrency Patterns

## Memory Operations Overview

### memory_insert (Safest)
- Appends content to end of block
- Minimal race condition risk
- PostgreSQL row-level locking prevents simultaneous writes

### memory_replace (Moderate Risk)
- Locates and swaps exact string matches
- Potential failure if target string changes between read and write
- Use retry logic for critical operations

### memory_rethink (Highest Risk)
- Completely overwrites block content
- Last-writer-wins logic
- Risk of data loss with multiple agents accessing shared blocks

## Concurrency Patterns

### 1. Append-Only Blocks

Use memory_insert exclusively for safe concurrent writes:

```yaml
interaction_log:
  description: "Append-only log of interactions. Use memory_insert only."
```

Benefits:
- Safe concurrent writes
- Audit trail preserved
- No data loss risk

### 2. Agent-Owned Blocks

Assign dedicated memory spaces to each agent:

```yaml
agent_1_context:
  description: "Agent 1's exclusive context. Only Agent 1 writes here."

agent_2_context:
  description: "Agent 2's exclusive context. Only Agent 2 writes here."
```

Eliminates write conflicts entirely.

### 3. Coordinator Pattern

One agent manages shared state while workers report via append-only logs:

```yaml
shared_state:
  description: "Coordinator-managed state. Workers read only."
  # Only coordinator uses memory_replace/rethink

worker_reports:
  description: "Workers append reports here. Coordinator reads and processes."
  # Workers use memory_insert only
```

### 4. Timestamp-Based Merging

Include temporal data to track and reconcile concurrent updates:

```yaml
task_updates:
  value: |
    [2024-01-15 10:30] Agent A: Started task X
    [2024-01-15 10:31] Agent B: Completed task Y
    [2024-01-15 10:32] Agent A: Task X blocked on dependency
```

## Critical Safeguards

PostgreSQL's row-level locking prevents simultaneous writes but doesn't merge changes.

**Best practices:**
- Prefer memory_insert for shared blocks
- Establish clear ownership for blocks
- Design append-only where feasible
- Avoid memory_rethink in multi-agent scenarios
- Implement retry logic for memory_replace
- Monitor block growth
- Validate designs through concurrent access testing

## Bruce Context

Bruce currently uses a single Letta agent (bruce-music), so concurrency is not an immediate concern. These patterns become relevant if:
- Multiple Letta agents share memory blocks
- The agent processes concurrent requests
- Future multi-agent architectures are implemented
