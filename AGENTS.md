# Dotfiles

Public personal dotfiles for macOS, Linux servers, Codespaces and Ubuntu Desktop. Copy files directly. Keep machine profiles separate.

## Before editing

- Run `git status --short --branch`. Respect closer `AGENTS.md` files and preserve unrelated changes. For independent Orca worktrees start from `origin/main` unless stacking. Keep provisioning and device updates out of setup hooks.
- Never publish secrets, live settings, pairing links, private themes or backups. Keep `~/.secrets` private. Preserve recovery copies, local overrides and symlink checks.
- For independent parallel work follow [multi-agent guidance](docs/multi-agent.md). Use separate worktrees for concurrent edits and one lead for integration and verification.

## Find the relevant rules

Before changing a listed area, read its section of [the maintenance guide](docs/agent-reference.md) for constraints and checks. Use `rg -n '^## ' docs/agent-reference.md` and read the matching range.

| Area | Section |
| --- | --- |
| Install, update, sync, Mac mini, shell, Ghostty, Brewfile | [Desktop and sync](docs/agent-reference.md#desktop-and-sync) |
| Ubuntu Desktop and its isolated profile | [Linux desktop](docs/agent-reference.md#linux-desktop) |
| Server scripts, shared hosting and bootstrap | [Servers](docs/agent-reference.md#servers) |
| Skills, plugins, MCPs, Claude accounts and managed rules | [Agent setup](docs/agent-reference.md#agent-setup) |
| Orca services, tunnels, themes and tools | [Orca](docs/agent-reference.md#orca) |
| SDK tools and repository cloning | [Developer tools](docs/agent-reference.md#developer-tools) |
| OpenWrt | [Travel router](docs/agent-reference.md#travel-router) |
| Creator instructions, retired skills and video archives | [Creator projects](docs/agent-reference.md#creator-projects) |

## Boundaries and checks

- `update.sh` requires the expected origin, clean `main` and fast-forward updates. Preserve dry runs. Keep `mini.sh` shell-only. Linux Desktop may use only `linux-desktop.sh` and its allowlisted profile. Never capture server settings. Server hardening stays in the private setup repo.
- `config/agent/codex/AGENTS.md` supplies shared guidance. Keep the final model section Codex-only. Preserve unmanaged notes. Never sync credentials. Archive only reviewed exact matches of retired skills.
- Run relevant tests from the worktree, keep complete failures available and summarize results. Check `git diff --check`. See [CI](.github/workflows/dotfiles.yml) for full checks.
