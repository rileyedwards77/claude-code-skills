# Code Metrics Report Template

Use this template when generating the final metrics report.

```
# Code Metrics Report

## Summary
- **Net Change**: ±XXX lines across X files
- **Scope**: [Small/Medium/Large] change
- **Primary Impact**: [Implementation/Tests/Docs/Config]

## Code Volume
- Lines added: +XXX
- Lines removed: -XXX
- Net change: ±XXX lines
- Files: +X added, -X removed, X modified

## Distribution
- Implementation (src/): ±XXX lines (X files)
- Tests (tests/): ±XXX lines (X files)
- Documentation: ±XXX lines (X files)
- Configuration: ±XXX lines (X files)

## Complexity Changes
- Functions: +X added, -X removed (net: ±X)
- Classes: +X added, -X removed (net: ±X)
- TODOs: +X added, -X removed (net: ±X)
- Avg lines per function: [increased/decreased/stable]

## Dependencies
- Package dependencies: [+X added, -X removed]
- New packages: [list if any]
- Import statements: +X added, -X removed

## Test Coverage (LOC)
- Implementation: XXX lines
- Tests: XXX lines
- Ratio: X.XX:1 (test:impl)
- Coverage: [increased/decreased/maintained]

## Notable Patterns
- [Any significant observations]
- [Large deletions or additions]
- [Dependency concerns]
- [Test coverage changes]

## Validation Against Claims
[If engineer made claims like "removed 500 lines", validate them here]
- Claim: "Removed ~500 lines of subprocess code"
  Actual: Removed XXX lines from target directory
  Status: ✅ Validated / ⚠️ Partial / ❌ Doesn't match
```
