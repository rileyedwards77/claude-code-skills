# Memory Block Design Patterns

## Customer Support Agent

```yaml
persona:
  description: "Professional communication standards and support guidelines"

company_policies:
  description: "Company policies and procedures. Reference when handling requests."
  read_only: true

product_knowledge:
  description: "Product features and common issues"
```

## Coding Assistant

```yaml
persona:
  description: "Developer communication style and technical approach"

project_context:
  description: "Current project architecture and codebase understanding"

coding_standards:
  description: "Team's coding standards, style guide, and testing requirements"
  read_only: true
```

## Personal Assistant

```yaml
persona:
  description: "Assistant personality and communication approach"

schedule:
  description: "Upcoming appointments and commitments"

preferences:
  description: "User's communication style and priorities"
```

## Key Recommendations

- Keep individual blocks under 2000 characters
- Split data by topic when blocks grow
- Use append operations for concurrent access
- Use complete rewrites for less frequent updates

Design memory structures that prevent conflicts through:
- Careful sizing
- Strategic use of PostgreSQL's locking mechanisms
- Clear block ownership

## Bruce Configuration

Bruce uses four memory blocks:
- `human` - Family context (Edwards family details)
- `persona` - Agent identity (Bruce, Australian English)
- `current_context` - Session state
- `ai_collaborators` - AI agents that work with Bruce
