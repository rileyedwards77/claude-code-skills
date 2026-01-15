# Memory Block Size Management

## Core Guidelines

- Blocks typically hold 2000-5000 characters
- Total core memory should stay under 80% of context window
- Reserve space for conversation and tool outputs

For a 32k context window:
- Allocate approximately 20k tokens for core memory
- Reserve 5k for active conversation

## Growth Management Strategies

### 1. Topic-Based Splitting

Divide blocks covering multiple independent subjects into focused, single-purpose blocks:

```yaml
# Before: One overloaded block
customer_info:
  value: "Business details... Preferences... History..."

# After: Focused blocks
customer_business:
  value: "Industry, size, key contacts..."

customer_preferences:
  value: "Communication style, priorities..."

customer_history:
  value: "Past interactions, resolved issues..."
```

### 2. Temporal Splitting

Separate recent data from historical information:

```yaml
recent_interactions:
  description: "Last 5 interactions. Move older entries to archival memory."

# Older content → archival_memory_insert
```

### 3. Archival Migration

Move infrequently accessed data using `archival_memory_insert`:
- Past summaries
- Completed tasks
- Historical records

Retrieve later via `archival_memory_search`.

### 4. Consolidation

Rewrite blocks concisely using `memory_rethink`:

```yaml
# Before (verbose)
project_context:
  value: |
    The project is a web application.
    It uses React for the frontend.
    The backend is Python with FastAPI.
    We're currently working on authentication.
    The deadline is next Friday.
    There are 3 team members.

# After (condensed)
project_context:
  value: |
    React/FastAPI web app. Current: authentication.
    Deadline: Friday. Team: 3 members.
```

## Proactive Management

- Monitor high-growth blocks (interaction histories, task lists)
- Design blocks with bounded growth through append-limits
- Establish archival thresholds around 1500 characters

## Warning Indicators

Take action when:
- Blocks approach character limits
- Agent struggles locating information within blocks
- Blocks contain multiple unrelated topics
- Blocks contain rarely-referenced historical data
