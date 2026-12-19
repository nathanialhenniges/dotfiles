# Design workflow in Codex, Claude Code, and ChatGPT Web

## Sync Codex and Claude Code on both Macs

Run `./scripts/setup-design-agents.sh` from this checkout with `codex`,
`claude`, and `npx` on PATH. This is separate from the shell-only Mac mini
profile. It installs Design References and Web Design Guidelines for Codex and Claude Code
and keeps backups of changed skill files. It adds the public Screenrove endpoint
when no server with that name exists. It does not transfer credentials.

Impeccable uses its upstream installer for the client-specific files and engine.
The setup installs the pinned version when missing and keeps existing installs.
Start a new agent session after setup. In Codex, ask Screenrove to find desktop
settings references. In Claude Code, use the same search or check `/mcp`.

Use the [creator guides](creator-projects/README.md) for brand, interface reviews
and handoffs. Both agents read the same Markdown files from this checkout. If you prefer the
marketplace edition of Impeccable, look for it under Plugins in the Codex app.
Use one Impeccable installation per client to avoid duplicate skills.

## Review a screen in ChatGPT

Copy the opening block from [Interface Review](creator-projects/guides/mrdw-uiux-review.md)
into Chat. For a full review, attach the Markdown guide and an approved
screenshot or URL. On MrDemonWolf work, add the [Brand Guide](creator-projects/guides/mrdw-brand-guidelines.md)
if needed. For ongoing work use the [project instructions](creator-projects/README.md).

Ask for the most important issue, its impact and one way to verify the fix.
Mark keyboard behavior and other states that the screenshot cannot show as
untested. When looking for live examples, use [Screenrove](https://screenrove.com/)
or its [agent guide](https://screenrove.com/agents) if a connection is available.
