# Script Design Patterns

## SKILL.md ↔ Script Deduplication

After creating scripts, audit SKILL.md for duplication:

| In SKILL.md | In Script | Action |
|-------------|-----------|--------|
| Workflow guidance | Executable code | Keep both |
| Command examples | Same commands | Remove from SKILL.md |
| Output interpretation | Output formatting | Keep interpretation in SKILL.md |
| Schema/reference docs | Query logic | Keep docs in SKILL.md |

**Pattern:** SKILL.md describes *what* and *when*; scripts handle *how*.

**Before:**
```markdown
## Check Context Pressure

```bash
curl -s "$API/v1/agents/$ID/blocks" | python3 -c "
import json, sys
data = json.load(sys.stdin)
for b in data:
    pct = len(b['value']) / b['limit'] * 100
    print(f\"{b['label']}: {pct:.0f}%\")
"
`` `
```

**After:**
```markdown
## Check Context Pressure

```bash
scripts/block_pressure.sh music
`` `

Shows: ⚠️ >80% needs attention, 📋 >60% consolidation candidate.
```

## Common Script Bugs

**API pagination:** Many APIs default to `limit=10`. Always add explicit `?limit=` parameters when listing agents, tools, or blocks.

**Schema drift:** Database columns change. Verify queries against actual schema before assuming column names are correct (e.g., `agent_id` → `archive_id` with join table).

**Environment:** macOS lacks `timeout` command. Use background process + kill pattern instead.
