# Documentation Standards

Core standards for project documentation.

## 1. Information Hierarchy

Documentation follows a three-level hierarchy:

**Root README** (`/README.md`, `CLAUDE.md`):
- High-level architecture overview
- Quick start guide
- Project philosophy and context
- Links to deeper documentation

**Module README** (e.g., `src/services/README.md`):
- Module purpose and responsibilities
- API overview (what's exposed)
- Integration patterns
- Cross-cutting concerns

**Component README** (e.g., `src/services/calendar/README.md`):
- Implementation details
- Usage examples
- Component-specific patterns
- Testing guidance

**Rule**: Don't duplicate content across levels. Each level adds detail, doesn't repeat.

**Child consolidation**: If a child README would just repeat the parent, consolidate it to a navigation pointer: "See `lib/README.md` for component details."

**Prefer tables** for file/component listings - more scannable than prose:
```markdown
| File | Purpose |
|------|---------|
| `service.py` | Business logic |
| `schemas.py` | Pydantic models |
```

## 2. Temporal Language

**Technical implementation docs use present tense:**
- ✅ "SDK adapters use the `@tool` decorator"
- ✅ "The calendar service requires EventKit permissions"
- ❌ "Currently migrating to SDK pattern"
- ❌ "As of October, the weather adapter is complete"
- ❌ "Recently updated to use Pydantic v2"

**Exceptions** (temporal language is OK):
- `docs/proposals/` - Proposals have timelines and status
- `docs/decisions/` - Decision logs record history
- `backlog.md` - Task tracking by nature
- Project README - High-level project status
- Changelogs

**Why**: Technical docs describe how things work NOW, not when they changed or what's coming.

## 3. Code Examples vs File References

**Use code snippets** (keep ≤5 lines):
- CLI commands: `npm run dev`, `python main.py`
- Minimal syntax: `@tool` decorator usage
- Config templates: JSON/YAML examples
- Import statements: `from myproject.services import handler`

**Use file references** (>5 lines or duplicates implementation):
- Implementation details: "See `src/services/weather/handler.py` for implementation"
- Full class definitions
- Complete function implementations
- Anything that duplicates actual code
- **Config blocks** - Even short ones duplicate `config/*.json` or `config/*.toml`
- **Props/interfaces** - These exist in `.svelte` or `.ts` files

**Rule**: If code block would become outdated when implementation changes → file reference.

## 4. Claude Code Optimisation

Documentation should be optimised for Claude Code to work on the codebase effectively.

**Focus on**:
- WHY decisions were made
- Constraints and gotchas
- When to use which pattern
- What NOT to do
- Dependencies and relationships

**Avoid** ("suck-eggs" content):
- Tutorial content ("What is Python?")
- Boilerplate ("This is the README for...")
- Generic explanations without project context
- Step-by-step instructions that code comments would cover
- Migration notes explaining deprecated patterns
- "Best practices" stating obvious things
- Verbose CLI output examples
- "Future Enhancements" sections (move to backlog/issues)

**Rule**: Every doc should answer "What does someone need to know to work on this?"

## 5. Technical Accuracy

**Verify**:
- File paths exist and are correct
- Function signatures match actual implementation
- API descriptions match current behaviour
- No references to deleted/moved code
- Terminology consistent across codebase

**Common issues**:
- Outdated paths after refactoring
- Function signatures changed but docs didn't
- References to removed features
- Inconsistent naming (tool vs function vs method)

## 6. Language Consistency

**Maintain consistent spelling throughout the project.** If the project has a documented locale preference (e.g., in CLAUDE.md or a style guide), follow it. Common variations to watch:

- British/Australian: colour, organise, centre, analyse
- American: color, organize, center, analyze

Pick one style and use it consistently across all documentation.

## 7. Maintenance Principles

**Keep docs living**:
- Update docs when code changes
- Remove outdated sections, don't just mark them
- Prefer file references over duplicating code
- Link related docs together

**Don't create**:
- Docs for trivial code (self-explanatory functions)
- Duplicate explanations across multiple files
- Documentation that repeats what code clearly shows
- Over-engineered doc structures for simple components
