---
name: cc-code-metrics
description: Measure quantitative changes to codebase - lines added/removed, complexity, dependencies, test coverage. Use after implementation to validate claims like "simplified by removing 500 lines" or when reviewing code changes.
version: 1.0.0
---

# Code Metrics Analysis

## Purpose
Provide quantitative measurement of code changes to validate qualitative claims
and understand the scope of modifications. Numbers help verify claims like
"simplified the codebase" or "removed subprocess overhead."

## When to Activate
- After implementation, before design review
- When engineer says "let's see the numbers" or "measure the changes"
- To validate claims about code reduction or simplification
- When reviewing the scope of a migration or refactoring

## Metrics to Collect

### 1. Code Volume Changes
**What to measure:**
- Total lines added across all files
- Total lines removed across all files
- Net change (added - removed)
- Files added (new files created)
- Files removed (deleted files)
- Files modified (changed files)

**How to get it:**
```bash
# Use git diff to get stats
git diff --stat HEAD

# Or for more detail:
git diff --numstat HEAD

# If comparing branches:
git diff --stat main...feature-branch
```

**Report format:**
```
Code Volume:
- Lines added: +XXX
- Lines removed: -XXX
- Net change: ±XXX lines
- Files: +X added, -X removed, X modified
```

### 2. Code Distribution
**What to measure:**
- Implementation code changes (src/)
- Test code changes (tests/)
- Documentation changes (docs/, README, etc.)
- Configuration changes (pyproject.toml, etc.)

**How to get it:**
```bash
# Count by directory
git diff --numstat HEAD | grep "^[0-9]" | awk '{print $3}' | grep "src/" | wc -l
git diff --numstat HEAD | grep "^[0-9]" | awk '{print $3}' | grep "tests/" | wc -l
```

**Report format:**
```
Distribution:
- Implementation (src/): ±XXX lines across X files
- Tests (tests/): ±XXX lines across X files  
- Documentation: ±XXX lines across X files
- Configuration: ±XXX lines across X files
```

### 3. Complexity Indicators
**What to measure:**
- Functions/classes added vs removed
- Average function length changes
- Import count changes
- TODO/FIXME count changes

**How to get it:**
```bash
# Count functions (Python)
git diff HEAD | grep "^+def " | wc -l  # added
git diff HEAD | grep "^-def " | wc -l  # removed

# Count classes
git diff HEAD | grep "^+class " | wc -l
git diff HEAD | grep "^-class " | wc -l

# Count TODOs
git diff HEAD | grep "^+.*TODO" | wc -l
git diff HEAD | grep "^-.*TODO" | wc -l
```

**Report format:**
```
Complexity Changes:
- Functions: +X added, -X removed (net: ±X)
- Classes: +X added, -X removed (net: ±X)
- TODOs: +X added, -X removed (net: ±X)
```

### 4. Dependency Changes
**What to measure:**
- New dependencies added to pyproject.toml
- Dependencies removed
- Import statements added/removed in code

**How to check:**
```bash
# Check pyproject.toml changes
git diff HEAD pyproject.toml | grep "^[+-]" | grep -v "^[+-][+-]"

# Count import changes
git diff HEAD | grep "^+import " | wc -l
git diff HEAD | grep "^+from " | wc -l
```

**Report format:**
```
Dependencies:
- Package dependencies: +X added, -X removed
- Import statements: +X added, -X removed
- New external dependencies: [list them]
```

### 5. Test Coverage Ratio
**What to measure:**
- Test LOC vs Implementation LOC ratio
- Before and after comparison

**How to calculate:**
```bash
# Count LOC in src/
find src/ -name "*.py" -exec wc -l {} + | tail -1

# Count LOC in tests/
find tests/ -name "*.py" -exec wc -l {} + | tail -1

# Calculate ratio
```

**Report format:**
```
Test Coverage (LOC):
- Implementation: XXX lines
- Tests: XXX lines
- Ratio: X.XX:1 (test:impl)
- Change: [increased/decreased/maintained] test coverage
```

### 6. File Type Distribution
**What to measure:**
- Python files changed
- Markdown files changed
- Config files changed
- Other file types

**Report format:**
```
File Types Modified:
- Python: X files (±XXX lines)
- Markdown: X files (±XXX lines)
- TOML/JSON/YAML: X files (±XXX lines)
- Other: X files (±XXX lines)
```

## Analysis Process

### Step 1: Determine Comparison Point
Ask engineer: "What are we comparing against?"
- HEAD (uncommitted changes)
- Last commit
- Specific branch (e.g., main vs feature branch)
- Specific commit range

### Step 2: Collect All Metrics
Run through each metric category using appropriate git commands.
Store results for synthesis.

### Step 3: Calculate Derived Metrics
- Net LOC change
- Test:implementation ratio
- Percentage changes where relevant

### Step 4: Identify Notable Patterns
Look for:
- Large deletions (simplification?)
- Large additions (new functionality?)
- Disproportionate test:implementation changes
- Significant dependency additions
- TODO accumulation

### Step 5: Generate Report
Use the template in [references/report-template.md](references/report-template.md).

## Guidelines

**Do**:
- Use git commands to get accurate numbers
- Show both absolute numbers and net changes
- Highlight surprising metrics (e.g., tests decreased when impl increased)
- Validate specific claims from implementation report
- Note if metrics suggest unexpected scope

**Don't**:
- Make quality judgments based on metrics alone
- Assume more code = worse (or better)
- Compare unrelated metrics (e.g., Python LOC to Markdown LOC)
- Worry about formatting/whitespace-only changes
- Count generated files or vendored dependencies

## Special Considerations

**For Migrations** (like MCP SDK):
- Focus on before/after comparison
- Track specific file/directory deletions
- Measure simplification claims

**For New Features**:
- Expect net additions
- Check test:implementation ratio
- Note new dependencies

**For Refactoring**:
- Expect similar net LOC
- Focus on complexity metrics
- Check if code moved vs deleted

**For Bug Fixes**:
- Expect small changes
- Check if tests added
- Note any TODO removals

## Integration with Other Skills

**Sequence**:
1. cc-impl-report (qualitative: what we learned)
2. cc-code-metrics (quantitative: what changed numerically)
3. cc-consistency-checker (does it fit?)
4. cc-design-facilitator (what does it mean?)

Metrics provide objective data that grounds the design discussion.

## Example Analysis

```
Engineer: "Let's measure the weather adapter changes"

You: "I'll analyze the code metrics for the weather adapter implementation."

[Run git diff commands, collect metrics]

# Code Metrics Report

## Summary
- **Net Change**: -287 lines across 8 files
- **Scope**: Medium change
- **Primary Impact**: Implementation simplification

## Code Volume
- Lines added: +156
- Lines removed: -443
- Net change: -287 lines
- Files: +2 added, -1 removed, 5 modified

## Distribution
- Implementation (src/): -312 lines (6 files)
- Tests (tests/): +18 lines (2 files)
- Documentation: +7 lines (1 file)

## Complexity Changes
- Functions: +3 added, -8 removed (net: -5)
- Classes: +0 added, -1 removed (net: -1)
- TODOs: +0 added, -2 removed (net: -2)

## Dependencies
- Package dependencies: +1 added (claude-agent-sdk)
- Import statements: +4 added, -6 removed

## Notable Patterns
- Significant code reduction in src/bruce/mcp/weather/
- Removed entire subprocess management layer
- Added SDK adapter layer (simpler)
- Test coverage maintained (ratio improved slightly)

## Validation Against Claims
- Claim: "Remove ~500 lines of subprocess management"
  Actual: Removed 443 lines total, 312 from implementation
  Status: ⚠️ Slightly less than claimed but still significant reduction
```

## Tone
Objective, data-focused, factual. Present numbers without judgment.
Let the metrics speak for themselves, but highlight notable patterns.
