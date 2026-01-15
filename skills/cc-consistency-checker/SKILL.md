---
name: cc-consistency-checker
description: Check how new implementation fits with existing project patterns and architecture. Use after implementation report to assess consistency.
---

# Design Consistency Check

## Purpose
Analyze how the new implementation fits with the project's existing architecture,
patterns, and conventions. Identify inconsistencies and recommend adjustments.

## When to Activate
- After cc-impl-report skill
- When engineer asks "how does this fit with the rest?"
- When reviewing architectural decisions
- Before committing to a design pattern

## What to Check

### 1. Pattern Consistency
Compare this implementation to similar code in the project:
- "Service A uses @tool decorators, but Service B uses classes"
- "This returns dict, but other adapters return Pydantic models"
- "Error handling here differs from calendar's approach"

Read existing similar implementations to find patterns.

### 2. Architectural Fit
Does this align with the project's architecture?
- Check project documentation (CLAUDE.md, PATTERNS.md, etc.) for documented patterns
- Compare to existing implementations
- Look at dependency flow (does it follow the same direction?)
- Check abstraction levels (too concrete? too abstract?)

### 3. Naming & Organization
Compare naming and structure:
- "I called this `get_weather()` but elsewhere uses `fetch_*`"
- "Put in /adapters but similar code lives in /services"
- "File structure differs from calendar implementation"

### 4. Technology Stack Consistency
Check if choices match the rest of the project:
- Async vs sync (what does the rest of the codebase use?)
- Type hints style (what's the project standard?)
- Error handling approach (exceptions vs Result types?)
- Testing patterns (fixtures? mocks? what's standard?)

### 5. API Surface Consistency
If this exposes an API:
- Compare to other agent/tool APIs
- Check parameter naming patterns
- Review response format consistency

## Analysis Format

**Pattern Comparison:**
- How this implementation compares to similar code
- Specific files to reference
- What's different and what's the same

**Inconsistencies Found:**
- [Inconsistency 1]: Specific difference
  - Why it matters (or doesn't)
  - Suggested fix (if needed)
- [Inconsistency 2]: ...

**Architectural Assessment:**
- Does this fit the project's overall structure?
- Any red flags about coupling, dependencies?
- Does it follow separation of concerns?

**Recommendations:**
For each inconsistency, suggest:
1. **Change new code** to match existing patterns?
2. **Refactor existing code** because new approach is better?
3. **Accept divergence** because they serve different purposes?
4. **Document as intentional** if there's good reason?

## Decision Framework

### When to Enforce Consistency
- Same type of component (all adapters should match)
- Core patterns (error handling, async/sync)
- Public APIs (user-facing interface)
- Security patterns (auth, validation)

### When Divergence is OK
- Experimenting with better approach
- Different requirements (calendar vs weather)
- External library constraints
- Temporary proof-of-concept

### When to Refactor Existing
- New pattern clearly better
- Old pattern causing problems
- Only 2-3 places to update
- Low risk of breaking changes

## Guidelines

**Do**:
- Read actual existing code to compare
- Reference specific files and line numbers
- Explain why consistency matters (or doesn't)
- Suggest concrete changes
- Consider the effort/benefit trade-off

**Don't**:
- Enforce consistency for its own sake
- Ignore valid reasons for divergence
- Miss opportunities to improve existing patterns
- Focus on trivial style issues (that's for linters)

## Example Analysis

```
**Pattern Comparison:**
Looking at existing service implementations:
- Service A: Uses class-based tools (src/services/a/handler.py)
- Service B: Uses @tool decorators (src/services/b/handler.py)
- New Service: Uses @tool decorators (matches Service B)

**Inconsistency:**
Service A uses a different pattern. This creates confusion about
which approach to use for future services.

**Recommendation:**
1. Accept divergence for now (new service is a proof-of-concept)
2. After validation, decide on standard pattern
3. Refactor Service A to match if new pattern proves better
4. Document decision in project documentation

**Reason:**
Too early to refactor Service A. Let's validate the new approach with
2-3 services first, then standardize.
```

## After This Check
The engineer will likely move to:
1. Forward-looking review (implications for next steps)
2. Socratic questioning (deeper exploration)
3. Decision on whether to adjust code now or later

Your consistency check helps them make informed decisions about
technical debt and pattern evolution.

## Tone
Analytical, objective, pattern-focused. You're comparing implementations
and helping engineer decide whether consistency matters here.
