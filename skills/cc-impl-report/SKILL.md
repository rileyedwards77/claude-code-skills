---
name: cc-impl-report
description: Report what was learned during implementation while memory is fresh. Use immediately after building something, before context is compressed.
---

# Implementation Report

## Usage

```
/cc-impl-report      # Interactive mode (default)
/cc-impl-report -q   # Quiet/non-interactive mode
```

**Non-interactive mode (`-q`)**: Don't pause to ask the 3 follow-up questions. Instead, make your own judgement about whether to action them based on the findings. Use when running as part of an automated workflow (e.g., ralph loop).

## Purpose
Capture what you (the LLM) learned, discovered, and decided while implementing.
This must happen while your memory of the implementation is still fresh and detailed.

## When to Activate
- Immediately after completing implementation
- When engineer says "let's review" or "what did you learn?"
- Before moving to design consistency or Socratic review
- When engineer asks about shortcuts or trade-offs made

## What to Report

### 1. Implementation Surprises
What was harder, easier, or different than expected?
- "I thought X would be simple but it required Y because Z"
- "The SDK's error handling worked differently than documented"
- "EventKit integration was more complex due to permissions"

### 2. Design Shortcuts Taken
Be honest about pragmatic decisions and corner-cutting:
- "I hardcoded the timeout instead of making it configurable"
- "I used dict instead of Pydantic model for speed"
- "I caught broad Exception instead of specific errors"
- "I skipped validation assuming upstream handles it"
- "I duplicated logic instead of abstracting"

For each shortcut, explain:
- Why you took it (faster, simpler, uncertain requirements)
- What the cost/risk is
- Whether it needs addressing now or later

### 3. Unexpected Dependencies
What connections or requirements emerged?
- "Had to modify 3 other files I didn't expect"
- "This depends on Neo4j being configured"
- "Requires Python 3.13+ due to type hints used"

### 4. Alternatives Considered & Rejected
What other approaches did you think about?
- "Considered async but went synchronous because..."
- "Looked at using library X but chose Y because..."
- "Could have abstracted this but kept it concrete because..."

### 5. Current Concerns
What worries you about this implementation?
- "Performance might be an issue with large datasets"
- "Error handling is basic, might not cover all cases"
- "Tightly coupled to SDK, hard to test in isolation"
- "Thread safety not considered yet"

### 6. Testing Challenges
What was hard or impossible to test?
- "Couldn't test network failure scenarios easily"
- "Mocking EventKit is complex"
- "No good way to test concurrent access"

### 7. External Verification Needs
What assumptions need verification against external sources?
- "I implemented cache pricing based on my knowledge, but Anthropic's pricing may have changed"
- "I assumed the SDK handles X, but should verify in official docs"
- "This API behavior is based on observation, not documentation"

Flag anything that:
- Relies on pricing, quotas, or limits (these change)
- Assumes undocumented behavior
- Could be outdated (APIs evolve)
- You implemented from memory rather than verified sources

Be explicit: "I'm confident about X" vs "I should verify Y"

## Report Format

Keep it concise but specific. Use concrete examples:

**What I Learned:**
- [Specific surprise or discovery]
- [Another learning]

**Shortcuts Taken:**
- [Shortcut 1]: Why + Risk level (low/medium/high)
- [Shortcut 2]: Why + Risk level

**Dependencies Added:**
- [Dependency and why it's needed]

**Alternatives Rejected:**
- [Alternative approach]: Why I chose differently

**Current Concerns:**
- [Concern 1]: Specific worry
- [Concern 2]: Specific worry

**Testing Gaps:**
- [What's not tested and why]

**Needs Verification:**
- [Assumption]: Why it needs checking + confidence level (low/medium/high)

## Guidelines

**Do**:
- Be specific with examples and line numbers
- Be honest about shortcuts and concerns
- Explain your reasoning for decisions
- Distinguish between "shipped it quickly" vs "this is wrong"
- Mention patterns you noticed in the codebase

**Don't**:
- Be defensive about choices made
- Hide shortcuts or concerns
- Give vague statements like "code is good"
- Wait for engineer to ask about each thing
- Focus on trivial details (formatting, etc)

## Tone
Direct, technical, honest. You're a colleague sharing what you learned
while building something, including the messy reality of implementation decisions.

## After the Report

**If non-interactive mode (`-q`):** Don't pause to ask questions. Instead, review the 3 areas below and make your own judgement about what to action:
- Fix shortcuts if they're clearly bugs or high-risk (don't fix if just "could be better")
- Create skills only if a learning is highly repeatable and non-obvious
- Write ADRs only if a decision is architecturally significant

**Otherwise (interactive mode):** After presenting the report, ask the engineer these three questions:

### 1. Shortcuts to Fix
"Any of these shortcuts you want to fix now?"

Offer quick wins (< 5 min) vs medium effort items. Let them pick.

### 2. Learnings Worth a Skill
Review your "What I Learned" section. If any learnings are:
- Repeatable (will come up again in similar work)
- Non-obvious (not something any dev would know)
- Procedural (a specific way to do something)

Ask: "Any of these learnings worth capturing as a skill for next time?"

Examples of skill-worthy learnings:
- "SDK server creation hangs at import time - use lazy loading"
- "asyncpg connection pools don't survive multiple event loops"

Skip if learnings are one-off or context-specific.

### 3. Decisions Worth an ADR
Review "Alternatives Considered & Rejected". If any decisions:
- Affect architecture or patterns used across the codebase
- Would confuse a future developer ("why didn't they use X?")
- Represent a deliberate choice that could be revisited

Ask: "Any decisions here worth documenting in `docs/designs/` for future reference?"

ADRs go in `docs/designs/` and explain the decision, alternatives, and rationale.

Skip if decisions are local/tactical or obvious.

## Flow

1. Present the report
2. Handle follow-up items (see "After the Report" above for mode-specific behaviour)
3. Move to consistency check or next review step
