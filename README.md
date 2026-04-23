# Rawclaw Agent

**A self-improving AI agent by Rawgrowth Consulting.**

Self-learning, multi-platform AI agent with persistent memory, skill creation, and cross-session recall. Runs on a VPS via Telegram, Discord, Slack, WhatsApp, Signal — or CLI.

## Features

- **Learning loop** — Creates and refines skills from experience, maintains persistent memory
- **Multi-platform** — Telegram, Discord, Slack, WhatsApp, Signal via single gateway
- **Any model** — OpenRouter (200+ models), OpenAI, Anthropic, Nous Portal, NVIDIA NIM, HuggingFace
- **Runs anywhere** — Local, Docker, SSH, VPS, serverless (Modal/Daytona)
- **40+ tools** — File ops, web browsing, code execution, MCP support
- **Scheduled automations** — Built-in cron with natural language scheduling
- **Subagents** — Spawn parallel workstreams

## Setup

```bash
git clone <repo-url>
cd rawclaw-agent
./setup-rawclaw.sh
rawclaw setup
```

## Usage

```bash
rawclaw              # Start CLI
rawclaw gateway      # Start multi-platform gateway
rawclaw model        # Switch LLM provider/model
rawclaw tools        # Configure tools
rawclaw setup        # Interactive setup wizard
```

## License

MIT
