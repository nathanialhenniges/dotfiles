# Design workflow on both Macs

Run `./scripts/setup-design-agents.sh` from this checkout with `codex`,
`claude`, and `npx` on PATH. This is separate from the shell-only Mac mini
profile. It applies the tracked design and review skills to Codex and Claude Code
and keeps backups of changed skill files. It adds the public Screenrove endpoint
when no server with that name exists. It does not transfer credentials.

Impeccable uses its upstream installer for the client-specific files and engine.
The setup installs the pinned version when missing and keeps existing installs.
Start a new agent session after setup. In Codex, ask Screenrove to find desktop
settings references. In Claude Code, use the same search or check `/mcp`.

The personal skills in this checkout are the sync source. Agent runtimes outside
Codex and Claude Code need their own skill and MCP configuration.
