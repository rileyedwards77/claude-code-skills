# Memory Block Description Patterns

## Description Structure

Descriptions follow this pattern:
```
[What the block contains]. [When to reference it]. [When/how to update it].
```

## Read-Only Blocks

For static information like brand guidelines or API documentation:

```yaml
brand_guidelines:
  description: "Brand tone and style guidelines. Reference this when generating customer-facing content to ensure brand consistency."
  read_only: true

api_documentation:
  description: "API endpoints and usage patterns. Reference when helping with integration questions."
  read_only: true
```

## Active Blocks

For evolving information that the agent updates:

```yaml
customer_profile:
  description: "Customer's business context, priorities, and constraints. Update as you learn more about their needs."
  read_only: false

project_context:
  description: "Current project architecture and active tasks. Update as understanding evolves and work progresses."
  read_only: false
```

## Task Management Blocks

For tracking current work and outstanding items:

```yaml
current_task:
  description: "Active task details and implementation progress. Update as work advances and blockers are resolved."
  read_only: false

pending_items:
  description: "Outstanding questions and follow-up items. Add items as they arise, remove when resolved."
  read_only: false
```

## User Preference Blocks

For capturing communication styles and constraints:

```yaml
preferences:
  description: "User's communication preferences and working style. Update when the user provides corrections or new preferences."
  read_only: false
```

## Critical Guidelines

**Avoid vague descriptions:**
```yaml
# Bad
data:
  description: "Contains data"

# Good
customer_data:
  description: "Customer's account details and interaction history. Reference when personalising responses. Update after significant interactions."
```

**Use active voice:**
```yaml
# Bad
description: "Should be referenced when generating content"

# Good
description: "Reference when generating content to ensure consistency"
```

**Include clear update triggers:**
```yaml
# Bad
description: "User preferences"

# Good
description: "User's communication preferences. Update when the user provides corrections or expresses new preferences."
```

## Label Best Practices

- Use snake_case: `brand_guidelines` not `brand guidelines`
- Keep concise and descriptive: `customer_profile`, `project_context`
- Think like variable names, not full phrases
