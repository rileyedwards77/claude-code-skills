#!/bin/bash
# List tools attached to a Letta agent
#
# Usage:
#   ./list_tools.sh                    # Lists tools for default (general) agent
#   ./list_tools.sh --agent music      # Lists tools for music agent
#   ./list_tools.sh --agent general    # Lists tools for general agent
#   ./list_tools.sh <agent_id>         # Lists tools for specific agent ID
#   ./list_tools.sh --list             # Shows all Bruce agents

LETTA_API="http://localhost:8283"
DEFAULT_AGENT="bruce-general"

# Agent aliases (compatible with bash 3.x on macOS)
get_agent_name() {
    case "$1" in
        general) echo "bruce-general" ;;
        music) echo "bruce-music" ;;
        *) echo "" ;;
    esac
}

show_usage() {
    echo "Usage:"
    echo "  ./list_tools.sh                    # Lists tools for general agent (default)"
    echo "  ./list_tools.sh --agent music      # Lists tools for music agent"
    echo "  ./list_tools.sh --agent general    # Lists tools for general agent"
    echo "  ./list_tools.sh --all              # Lists ALL custom tools with agent attachments"
    echo "  ./list_tools.sh --list             # Shows all Bruce agents"
    echo "  ./list_tools.sh <agent_id>         # Lists tools for specific agent ID"
}

if [[ "$1" == "--list" || "$1" == "--find-agent" ]]; then
    echo "=== Bruce Letta Agents ==="
    curl -s "$LETTA_API/v1/agents/" | python3 -c "
import json, sys
agents = json.load(sys.stdin)
print(f\"{'id':50} {'name':20}\")
print('-' * 72)
for a in sorted(agents, key=lambda x: x['name']):
    if a['name'].startswith('bruce-'):
        print(f\"{a['id']:50} {a['name']:20}\")"
    exit 0
fi

if [[ "$1" == "--all" ]]; then
    echo "=== All Tools (with agent attachments) ==="
    # Get all tools and all agents, then cross-reference
    python3 -c "
import json, urllib.request

api = '$LETTA_API'

# Get all tools (with high limit to avoid pagination)
with urllib.request.urlopen(f'{api}/v1/tools/?limit=500') as r:
    tools = json.load(r)

# Get all bruce agents
with urllib.request.urlopen(f'{api}/v1/agents/?limit=100') as r:
    agents = [a for a in json.load(r) if a['name'].startswith('bruce-')]

# For each agent, get their tools (with high limit)
agent_tools = {}
for agent in agents:
    try:
        with urllib.request.urlopen(f\"{api}/v1/agents/{agent['id']}/tools?limit=200\") as r:
            for t in json.load(r):
                if t['id'] not in agent_tools:
                    agent_tools[t['id']] = []
                agent_tools[t['id']].append(agent['name'].replace('bruce-', ''))
    except Exception:
        pass

print(f\"{'name':40} {'tool_type':20} {'bytes':>8} {'agents':20}\")
print('-' * 92)
for t in sorted(tools, key=lambda x: (x.get('tool_type', ''), -len(json.dumps(x.get('json_schema', {}))))):
    schema_bytes = len(json.dumps(t.get('json_schema', {})))
    agents_str = ', '.join(sorted(agent_tools.get(t['id'], []))) or '-'
    print(f\"{t['name']:40} {t.get('tool_type', 'unknown'):20} {schema_bytes:>8} {agents_str:20}\")"
    exit 0
fi

if [[ "$1" == "--help" || "$1" == "-h" ]]; then
    show_usage
    exit 0
fi

# Handle --agent flag
AGENT_NAME="$DEFAULT_AGENT"
if [[ "$1" == "--agent" || "$1" == "-a" ]]; then
    if [[ -z "$2" ]]; then
        echo "Error: --agent requires a value (general or music)"
        exit 1
    fi
    ALIAS="$2"
    RESOLVED=$(get_agent_name "$ALIAS")
    if [[ -n "$RESOLVED" ]]; then
        AGENT_NAME="$RESOLVED"
    else
        echo "Error: Unknown agent '$ALIAS'. Available: general, music"
        exit 1
    fi
    shift 2
elif [[ -n "$1" ]]; then
    # Direct agent ID provided
    AGENT_ID="$1"
fi

# Find agent by name if not directly provided
if [[ -z "$AGENT_ID" ]]; then
    AGENT_ID=$(curl -s "$LETTA_API/v1/agents/?name=$AGENT_NAME" | python3 -c "import json,sys; data=json.load(sys.stdin); print(data[0]['id'] if data else '')")
    if [[ -z "$AGENT_ID" ]]; then
        echo "No $AGENT_NAME agent found. Use --list to see available agents."
        exit 1
    fi
    echo "Using agent: $AGENT_NAME ($AGENT_ID)"
fi

echo ""
echo "=== Tools Attached to Agent ==="
curl -s "$LETTA_API/v1/agents/$AGENT_ID/tools?limit=200" | python3 -c "
import json, sys
tools = json.load(sys.stdin)
print(f\"{'name':40} {'tool_type':20} {'schema_bytes':>12}\")
print('-' * 74)
for t in sorted(tools, key=lambda x: (x.get('tool_type', ''), -len(json.dumps(x.get('json_schema', {}))))):
    schema_bytes = len(json.dumps(t.get('json_schema', {})))
    print(f\"{t['name']:40} {t.get('tool_type', 'unknown'):20} {schema_bytes:>12}\")"

# Show context usage summary
echo ""
echo "=== Context Usage Summary ==="
CONTEXT_JSON=$(curl -s "$LETTA_API/v1/agents/$AGENT_ID/context" 2>/dev/null)
if [[ -n "$CONTEXT_JSON" ]]; then
    echo "$CONTEXT_JSON" | python3 -c "
import sys, json
d = json.load(sys.stdin)
max_ctx = d.get('context_window_size_max', 0)
cur_ctx = d.get('context_window_size_current', 0)
tools_tokens = d.get('num_tokens_functions_definitions', 0)
pct = (cur_ctx / max_ctx * 100) if max_ctx > 0 else 0
tools_pct = (tools_tokens / cur_ctx * 100) if cur_ctx > 0 else 0
print(f'Context: {cur_ctx:,} / {max_ctx:,} tokens ({pct:.1f}% used)')
print(f'Tools:   {tools_tokens:,} tokens ({tools_pct:.1f}% of context)')
"
else
    echo "(Could not fetch context from Letta API)"
fi
