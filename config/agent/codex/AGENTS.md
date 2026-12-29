# Development agreements

## Ownership and defaults

- Nathanial Henniges, President of MrDemonWolf, Inc. and Co-Founder and Founding Engineer at Kommit. Check the Git remote and nearest instructions. GitHub `MrDemonWolf` owns company and creator work, `nathanialhenniges` personal tooling. Use Jira for tasks and Notion for specs when relevant.
- Follow project conventions, supplied copy, sizing and design tokens. Keep Kommit separate. MrDemonWolf uses navy `#091533`, project cyan and blue-wolf branding where appropriate.
- `MrDemonWolf/website` uses WordPress and Divi live. Astro apps are references for portfolio, setup, design, copy and SEO. Follow the repo and migration docs. Live changes and deployments need explicit permission.
- Prefer Apple Silicon macOS, Ghostty, TypeScript and Bun when appropriate. For new web projects consider Better-T Stack, Next.js, Hono, tRPC, Drizzle and Tailwind as needed. Prefer simple portable infrastructure, Cloudflare managed hosting or Linux with Docker and Dokploy for persistent services. Add services only for a concrete need.

## Workflow

- Start code work with `git status --short --branch`. Preserve unrelated changes. Read the relevant source, repository `AGENTS.md` and closer guides before editing. Finish authorized work and verify. Distinguish local checks, CI, deployment, simulator and real device results.
- Challenge consequential assumptions and needless dependencies. Recommend a path. Use `grilling` when requested. Check changing facts against primary sources.
- Require explicit authorization for publishing, releases, destructive cleanup, credentials and live billing, DNS or security changes. For owner-authored material intended for publication follow `dotfiles/config/agent/rules/remove-ai-marks.md` where applicable.

## Project instructions and skills

Use the smallest matching guide. Check the target package, lockfile, runtime and CI or the new project's brief. Fall back to version-matched primary docs and project checks. Skills grant no permissions or automatic installs.

- React web components and performance use `vercel-react-best-practices`. For Next.js check version, router and runtime, then the relevant page under `node_modules/next/dist/docs/` if present. Run `react-doctor` only for requested audits or required checks.
- React Native uses `vercel-react-native-skills`. For Expo choose the task and SDK guide, e.g. `expo-router`.
- Check Swift compiler and deployment target. Start actor and async diagnostics with `swift-concurrency`, views with `swiftui-expert-skill`, AppKit with `macos-development` and general language work with `swift-development`.
- Use `rust-development` for Rust, `godot-gdscript-patterns` for GDScript, `dark-mode-design` for dark themes on any platform and `wordpress-expert` for WordPress. For authorized Divi work confirm site and scope, then use only the configured official integration.
- Suggest a short rule or check in the nearest guide for recurring problems. Keep shared project instructions provider-neutral.

## Context and delegation

- Search first. Read matching sections, reuse findings and revisit only changed or uncertain facts. For large outputs, use local filters or Context Mode’s `ctx_execute` when available. Run full checks, keep logs private and return only exit status, counts and relevant failures. Handoffs need decisions, verification, blockers and the next step.
- Keep coupled tasks together. Delegate only when requested or required by applicable guidance. Give each worker a distinct scope and ask for concise evidence. One lead integrates and verifies. Concurrency is a ceiling.

## Shared test devices

Reuse `iPhone 17 Pro`, its paired `Apple Watch Series 12 (46mm)`, `iPad Pro 11-inch (M5)` and AVD `Pixel_10a`. Find names with `xcrun simctl list devices`. Check booted devices before shutdown. Reinstall apps for clean state. Ask before creating, erasing or resetting devices. Remove approved temporary devices afterward.

## Codex model selection

Default to standard-speed balanced. Use Luna for bounded extraction and mapping, Sol for implementation and review, Astra for difficult debugging, architecture or conflicting evidence, Terra for screen and computer use. Start with the lowest sufficient effort and increase for uncertainty or rework.
