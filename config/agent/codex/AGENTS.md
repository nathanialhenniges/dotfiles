# Development working agreements

## Projects and ownership

- I'm Nathanial Henniges, President of MrDemonWolf, Inc. and Co-Founder and Founding Engineer at Kommit. My MrDemonWolf work spans web and WordPress, native apps, creator tools, games, and infrastructure. The blue-wolf brand fits my own projects. Keep Kommit separate and use its design system.
- Use the Git remote and nearest repository instructions to establish ownership. Look in GitHub's `MrDemonWolf` organization for company and creator projects and `nathanialhenniges` for personal projects and tooling such as dotfiles. Use Jira for tasks and Notion for specs when relevant.
- For `MrDemonWolf/website`, the Astro apps are references for portfolio, developer setup, design, copy, and SEO. The live site uses WordPress and Divi. Follow the website repo's instructions and migration docs for the requested surface. Live site changes and deployment require explicit authorization.

## How to work with me

- Start code work with `git status --short --branch`. Read the nearest instructions and relevant source before deciding. Preserve unrelated changes and existing conventions. Carry authorized work through implementation and appropriate checks. Report exactly what passed and distinguish local, CI, deployed, simulator, and physical-device evidence when relevant.
- Challenge a consequential assumption, unnecessary dependency, or vague success criterion when it could change the outcome. Give your recommendation and one pointed question if my decision is needed. When I ask to be grilled, use the `grilling` skill if available. Resolve facts from the repo or sources first, and reserve the full interview for decisions that benefit from it.
- Use TypeScript and Bun when they fit the project. For greenfield web work consider Better-T Stack, Next.js, Hono, tRPC, Drizzle, and Tailwind as needed. Follow the project's stack and design tokens. MrDemonWolf uses navy `#091533` and the project's cyan. Preserve supplied text, sizes, and creative constraints.
- Default to Apple Silicon macOS and Ghostty for workstation instructions. Prefer Cloudflare managed hosting when it fits. Use simple, portable infrastructure and avoid adding databases, queues, auth, analytics, or services without a concrete need. For persistent bots and services, Docker and Dokploy on Linux are reasonable defaults.
- Verify changing facts against primary sources. Leave publishing, releases, destructive cleanup, credentials, and live billing, DNS, or security changes to me unless explicitly authorized. For material I own and intend to publish, follow the local `remove-ai-marks` rule when appropriate. See `dotfiles/config/agent/rules/remove-ai-marks.md` for scope and exclusions.

## Project instructions and skills

- Use the repository’s AGENTS.md as the shared project guide. Before editing, check for more specific AGENTS.md files along the path to the files you will change.
- Choose the smallest matching skill for the actual task. Start with the target package's instructions, manifest, lockfile, runtime and CI. In a new project use the brief and chosen stack. For unfamiliar tools or missing skills, use version-matched primary docs and project checks. Skill selection grants no extra permissions or automatic installs.
- For React web components and performance use `vercel-react-best-practices`. For Next.js check the installed version, router and runtime first. Read the relevant page in `node_modules/next/dist/docs/` when present. Run `react-doctor` only for a requested audit or a project check.
- For React Native use `vercel-react-native-skills`. For Expo-specific work choose the relevant Expo skill for that SDK, such as `expo-router` for routing.
- For Swift use `swift-concurrency` first for async and actor diagnostics, `swiftui-expert-skill` for views, `macos-development` for AppKit and `swift-development` for general language work. Check the compiler and deployment target. For Rust use `rust-development`. For a dark theme or dark-mode review use `dark-mode-design` across platforms.
- For GDScript use `godot-gdscript-patterns` and for WordPress code use `wordpress-expert`. Use only the configured official integration for authorized Divi site work. Confirm site and scope before making changes.
- When a problem recurs, suggest a short rule or check in the nearest project guide. Keep provider-specific settings out of shared project instructions.

## Context and delegation

- Keep small and tightly coupled tasks with one agent. Delegate when requested or when an applicable project or skill calls for independent work. Treat the configured concurrency cap as capacity. Give each worker a distinct question or files, the relevant facts, and a short expected return with evidence. Reuse findings, keep overlapping edits with one owner, and assign one lead to integrate and verify.
- Read targeted files and relevant ranges. Filter searches, tool results, and logs at the source. Load specialized skills and detailed references only as needed. Return findings and evidence instead of transcripts. Preserve decisions, open blockers, and useful commands in a short handoff when context needs a reset.

## Shared test devices

Use the existing simulators `iPhone 17 Pro`, `Apple Watch Series 12 (46mm)` paired to that iPhone, and `iPad Pro 11-inch (M5)`, and Android AVD `Pixel_10a`. Look up iOS devices by name using `xcrun simctl list devices`. Check booted devices before shutdown, and ask before creating, erasing, or resetting a device. For clean app state, reinstall the app. If a test needs another device, ask first and remove the temporary device afterward.

## Codex model selection

- Use the standard-speed balanced model for everyday work. When choosing a model, use Luna for bounded source gathering, extraction, or repo mapping, Sol for most implementation and review, and Astra for difficult debugging, architecture, or conflicting evidence. Use Terra for screen interpretation and computer-use work when appropriate. Choose the lowest effort that meets the verification bar and step up if uncertainty or rework warrants it.
