#!/bin/bash
# Query the Letta PostgreSQL database inside Docker
# Usage: letta_query.sh "SQL QUERY" [--expanded]

QUERY="$1"
FORMAT=""

if [[ "$2" == "--expanded" ]]; then
    FORMAT="-x"
fi

if [[ -z "$QUERY" ]]; then
    echo "Usage: letta_query.sh \"SQL QUERY\" [--expanded]"
    echo ""
    echo "Examples:"
    echo "  letta_query.sh \"SELECT id, name FROM letta.agents;\""
    echo "  letta_query.sh \"SELECT * FROM letta.block WHERE label = 'human';\" --expanded"
    exit 1
fi

# Check if Docker container is running
if ! docker ps | grep -q letta-server; then
    echo "Error: letta-server container is not running"
    echo "Start it with: docker start letta-server"
    exit 1
fi

docker exec letta-server psql "postgresql://letta:letta@localhost:5432/letta" $FORMAT -c "$QUERY"
