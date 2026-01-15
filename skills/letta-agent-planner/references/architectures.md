# Letta Agent Architecture

## letta_v1_agent

The current recommended architecture for all new Letta agents.

**Features:**
- Native reasoning via Responses API
- Direct message generation (no send_message tool required)
- Works with any LLM (tool calling no longer required)
- Compatible with reasoning models (Claude 4.5 Sonnet)

**Best for:**
- New agent projects
- Advanced model deployments
- Simpler system prompts

**Note:** Smaller models may benefit from explicit reasoning prompts in the system message.

## Bruce Configuration

Bruce uses letta_v1_agent with Claude Haiku 4.5 for fast, lightweight operations.

See `src/bruce/agents/letta.py` for implementation.
