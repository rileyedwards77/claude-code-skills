# Memory Block Patterns by Domain

## Customer Support Agent

```yaml
persona:
  description: "Professional communication standards and support approach"
  read_only: false

company_policies:
  description: "Company policies and procedures. Reference when handling customer requests."
  read_only: true

product_knowledge:
  description: "Product features and common issues. Update when learning new solutions."
  read_only: false

customer:
  description: "Current customer's context and history. Update as you learn more about them."
  read_only: false
```

## Coding Assistant

```yaml
persona:
  description: "Developer communication style and technical approach"
  read_only: false

project_context:
  description: "Current project architecture and codebase understanding. Update as project evolves."
  read_only: false

coding_standards:
  description: "Team's coding standards, style guide, and testing requirements. Reference before code suggestions."
  read_only: true

current_task:
  description: "Active task, implementation progress, and blockers. Update as work progresses."
  read_only: false
```

## Personal Assistant

```yaml
persona:
  description: "Concise assistant personality and communication approach"
  read_only: false

schedule:
  description: "Upcoming appointments and commitments. Update when scheduling changes."
  read_only: false

preferences:
  description: "User's communication style preferences and priorities. Update when corrections provided."
  read_only: false
```

## Pattern Summary

Each domain uses similar structural patterns:
- A **persona** block defining approach and style
- **Context-specific knowledge blocks** (some read-only for reference)
- **Dynamic blocks** updated during interactions

Keep individual blocks under 2000 characters and split by topic when needed.
