# Design workflow in Codex, Claude Code, and ChatGPT Web

## Sync Codex and Claude Code on both Macs

Run `./scripts/setup-design-agents.sh` from this checkout with `codex`,
`claude`, and `npx` on PATH. This is separate from the shell-only Mac mini
profile. It applies the tracked design and review skills to Codex and Claude Code
and keeps backups of changed skill files. It adds the public Screenrove endpoint
when no server with that name exists. It does not transfer credentials.

Impeccable uses its upstream installer for the client-specific files and engine.
The setup installs the pinned version when missing and keeps existing installs.
Start a new agent session after setup. In Codex, ask Screenrove to find desktop
settings references. In Claude Code, use the same search or check `/mcp`.

The personal skills in this checkout are the sync source. After updating the
checkout on each Mac, rerun the setup script on each machine. If you prefer the
marketplace edition of Impeccable, look for it under Plugins in the Codex app.
Use one Impeccable installation per client to avoid duplicate skills.

## Add the workflow to ChatGPT Web

1. Open the [Impeccable listing](https://chatgpt.com/plugins/plugins_6a5028ae047081918e3dfde753112690)
   in the intended workspace and select **Install plugin** if available. Use
   Codex for the local engine, project files, and local browser tooling.
2. Go to **Plugins > Skills > Add > Upload from your computer** if your
   workspace allows skill uploads. Package each skill separately with its
   `SKILL.md` and supporting files. Start with
   [Design References](../config/agent/codex/skills/mrdw-design-references) and
   [UI/UX Review](../config/agent/codex/skills/uiux-review). Add
   [Web Design Guidelines](../config/agent/codex/skills/web-design-guidelines)
   if you want the exact bundled review rules. See the
   [ChatGPT skills guide](https://help.openai.com/en/articles/20001066-skills-in-chatgpt)
   for workspace eligibility and permissions.
3. Add Screenrove separately as a custom MCP app if the workspace supports it.
   Use `https://screenrove.com/mcp` with **No authentication**. The public
   website remains a fallback. See the [Screenrove agent guide](https://screenrove.com/agents).
4. Open a fresh chat in that workspace and ask for a review of a supplied
   screenshot using two real references. Confirm that the expected skills are
   available and that Screenrove returns a real result if connected.

Repeat the relevant uploads after changing the source files. Local dotfiles
sync does not deploy skills or MCP connections to ChatGPT Web.
