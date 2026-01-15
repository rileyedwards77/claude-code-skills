---
name: cc-doc-checker
description: Review documentation for hierarchy, accuracy, AI-readability, and maintenance. Use when updating docs in src/ or before committing documentation changes. Checks for duplication across levels, temporal language in technical docs, and code snippet vs file reference decisions.
---

# Documentation Review

Review project documentation against the standards in `references/standards.md`.

**What makes good documentation**: Concise, focused READMEs that explain WHY, not just WHAT. Avoid duplication across hierarchy levels.

## Review Checklist

For each doc, check these areas (details in doc-standards.md):

### 1. Hierarchy (Standard #1)
- Read parent, sibling, and child READMEs
- Flag cross-level duplication
- Check if child should consolidate to navigation pointer

### 2. Temporal Language (Standard #2)
- Flag: currently, recently, as of, status
- Flag "Future Enhancements" sections → move to backlog with `to-review` label
- Exempt: proposals, decisions, changelogs

### 3. Code Examples (Standard #3)
- >5 lines or duplicates implementation → file reference
- Config blocks and props/interfaces → always file reference

### 4. Claude Code Optimisation (Standard #4)
- Has WHY, not just WHAT?
- Flag suck-eggs content: migration notes, best practices, verbose output examples

### 5. Technical Accuracy (Standard #5)
- Verify file paths exist
- Check function signatures match code

### 6. Language Consistency (Standard #6)
- Scan for spelling inconsistencies (check project's locale preference if documented)

### 7. Scattered References
```bash
grep -r "OldClassName" --include="*.md" .
```
Catch stale references in CLAUDE.md, PATTERNS.md, other READMEs.

## Report Format

```
**[Category] Issues:**
- [Issue]: What's wrong
- [Fix]: Specific correction
- [Priority]: Critical / Moderate / Minor

**Summary:**
- Must Fix: [critical issues]
- Should Fix: [moderate issues]
- Optional: [minor issues]
```

**Priority guide:**
- Critical: Incorrect paths/APIs, confusing duplicates, status language in impl docs
- Moderate: Code blocks → file refs, missing WHY, inconsistent terms
- Minor: Spelling inconsistencies, wording tweaks

## Validation

After report, verify:
- [ ] Read adjacent hierarchy docs?
- [ ] Grepped for changed terms?
- [ ] Issues are specific with file/line refs?
- [ ] Respected temporal language exceptions?
