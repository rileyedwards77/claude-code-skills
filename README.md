# Claude Code Skills

A collection of reusable skills for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).

## Installation

Copy skills you want to use into your project's `.claude/skills/` directory.

## Available Skills

### Development Workflow

| Skill | Description |
|-------|-------------|
| **cc-design-facilitator** | Socratic questioning for design review - helps think through trade-offs, failure modes, and alternatives |
| **cc-code-metrics** | Quantitative code change analysis - LOC, complexity, dependencies, test coverage |
| **cc-code-checker** | Multi-language quality checks (ruff, pyright, vulture, pytest, eslint, knip) |
| **cc-git-worktree** | Guide for parallel branch development using git worktrees |
| **cc-impl-report** | Capture learnings immediately after implementation |
| **cc-consistency-checker** | Compare new implementations against existing codebase patterns |
| **cc-doc-checker** | Documentation quality review (hierarchy, accuracy, temporal language) |
| **cc-ralph** | Iterative self-correction loop with safe defaults |

### MCP Development

| Skill | Description |
|-------|-------------|
| **cc-mcp-creator** | Comprehensive guide for creating high-quality MCP servers |
| **cc-mcp-checker** | Review MCP servers for context efficiency and best practices |

### Skill Development

| Skill | Description |
|-------|-------------|
| **cc-skill-creator** | Guide for creating effective Claude Code skills |

### Letta Agent Development

| Skill | Description |
|-------|-------------|
| **letta-memory-architect** | Guide for designing effective Letta memory architectures |
| **letta-agent-planner** | Guide for designing Letta agents (architecture, models, tools) |
| **letta-db-query** | Query Letta PostgreSQL database for debugging |
| **letta-tool-manager** | Create and manage Letta agent tools |

## Skill Maturity

**Ready to use** - minimal or no adaptation needed:
- cc-design-facilitator
- cc-code-metrics
- cc-git-worktree
- cc-mcp-creator
- cc-skill-creator
- letta-memory-architect
- cc-code-checker

**Needs customisation** - good patterns but may reference project-specific conventions:
- cc-impl-report
- cc-consistency-checker
- cc-doc-checker
- cc-ralph
- cc-mcp-checker
- letta-agent-planner
- letta-db-query
- letta-tool-manager

## Contributing

Contributions welcome! Please ensure skills are:
- Self-contained with clear SKILL.md documentation
- Not tightly coupled to specific project infrastructure
- Following the patterns in cc-skill-creator

## Licence

MIT
