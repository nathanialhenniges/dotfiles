# MrDemonWolf creator skills

Use **YouTube**, **Twitch** or **Social Media** for day-to-day ChatGPT work.
Keep **MrDemonWolf** for the business. Choose a skill for one repeatable job.
A plugin installs a group of skills together. Connected apps supply account
access when signed in and authorized.

![Nine blue skill icons with their names](creator-skill-icons.png)

## Use one skill in a chat

1. Start **Chat → Instant**. Use **+** in the message box and choose a skill, or type `@` and part of its display name.
2. Select the skill from the list. Check for its chip and confirm the composer still shows **Instant**.
3. Ask for the actual task. For example, “Write the YouTube description for my finished lyric video ‘Who Starts It’ by MrDemonWolf. Use the approved channel guide. Draft here only.”

[OpenAI's skill guide](https://learn.chatgpt.com/docs/build-skills) describes
direct selection. Opening a skill from the directory can start in Work.
If Chat cannot read a required reference, attach the matching guide from
`guides/` to that chat. Use Project Sources for recurring work. The skill
chip confirms selection. Check the output before relying on it.

## Pick the job

| Skill | Local Codex command | Example |
|---|---|---|
| YouTube Producer | `$mrdemonwolf-youtube-producer` | Prepare the description for a finished video. |
| Social Planner | `$mrdw-social-post-planner` | Turn one reviewed Twitch clip into a Short and a Reel. |
| Brand Guide | `$mrdw-brand-guidelines` | Check the colors and use of my artwork. |
| Voice Editor | `$humanizer` | Edit my draft while keeping every fact and link. |
| Project Handoff | `$handoff` | Summarize what shipped, what passed and what comes next. |
| Interface Review | `$uiux-review` | Check this screen for readability and keyboard access. |
| Link Preview Art | `$mrdemonwolf-og-image` | Plan a share image for this page. |
| Wolf Demo URLs | `$random-wolf-url` | Suggest a wolf-themed example host. |
| Launch Review | `$launch-check` | Review this site's launch checklist. |

Search by display name in the picker. An app may show a namespace, a fallback
icon or the stable ID. For example, Codex may list `humanizer:humanizer`.
The Web exports use the existing `mrdw-` IDs so saved prompts still work.

## Build the upload files

From the dotfiles root, run with Python 3.10 or newer.

```sh
python3 scripts/export-creator-skills.py ~/Developer/nathanialhenniges/creator-skills
```

To refresh only YouTube, append `--skill-id mrdw-youtube-producer`.
The export is local. The personal planner profile stays out of these files.

| Destination | Choose one file per skill |
|---|---|
| [ChatGPT skills](https://help.openai.com/en/articles/20001066-skills-in-chatgpt) | Use **Skills → Add → Upload** where available. Pick the matching `web/*.zip`. Update an existing entry when possible. |
| [ChatGPT Projects](https://help.openai.com/en/articles/10169521-projects-in-chatgpt) | Select the matching `guides/*.md` in Sources and paste the matching project text below. Test in a fresh Instant chat inside the project. |
| [Claude](https://support.claude.com/en/articles/12512198-how-to-create-custom-skills) | Upload the corresponding `claude/*.zip`. Its top-level folder contains `SKILL.md`. |
| [Gemini Apps](https://support.google.com/gemini/answer/17094296?hl=en) | Use `web/*.zip` where skill uploads are enabled. Its `SKILL.md` is at the archive root. |
| [Grok](https://grok.com/news/grok-skills) | Give it the relevant `guides/*.md` and request a reusable skill. Confirm what it saved before relying on it. |

For [Claude Code](https://code.claude.com/docs/en/skills) or
[Grok Build](https://docs.grok.com/build/features/skills-plugins-marketplaces),
check existing skills first. If missing, extract a named skill folder from the
Claude ZIP into `~/.claude/skills/` or `~/.grok/skills/`. Grok Build can also
discover Claude skills. Avoid installing the same workflow through two paths.

The [Agent Den](https://github.com/MrDemonWolf/agent-den) plugin bundles the eight
MrDemonWolf-authored skills for Codex and Claude Code. Voice Editor uses Siqi
Chen's Humanizer and stays separate. On a Mac with the individual dotfiles
skills, use those directly. A [plugin](https://help.openai.com/en/articles/20001256-plugins-in-chatgpt)
can also bundle connected apps. The current skills bundle needs no account to
draft. Verify account access separately before requesting a save.

## ChatGPT Instant

Use Default memory for the private MrDemonWolf, YouTube, Twitch and Social
Media projects. Keep clients and other employers in separate project-only
contexts. Leave account-wide memory alone. Put the short rules in
**Project settings** and the long guide in **Sources**. Keep one current copy per guide. Use the picker for
the project icon. Skill artwork display depends on the app.

| Project | Paste into Project settings → Instructions | Add to Sources |
|---|---|---|
| YouTube | [YouTube](creator-projects/youtube.txt) | `guides/mrdw-youtube-producer.md` |
| Twitch | [Twitch](creator-projects/twitch.txt) | Optional approved run sheet |
| Social Media | [Social Media](creator-projects/social-media.txt) | `guides/mrdw-social-post-planner.md` |

In the YouTube chat, ask **“Make the social posts for this video.”** In
Twitch, say **“Make the social posts for this clip.”** Get distinct X,
LinkedIn, Instagram and Bluesky drafts. Name a subset to limit the output.
Stay in that chat to revise them. The settings include those rules even
when the skill files are unavailable. Ask for a **Social Media handoff**
only for a calendar, follow-ups, replies or results in the other project.

For a script, specify **iPhone**, **MacBook Pro** or **Mac mini**.
[Textream](https://textream.net/) uses spoken text with breathing room.
WolfCue web in Moblin on iPhone can use separate reaction cues. Check a short
take for audio and visible overlays before recording.

Keep the production package folder on the YouTube card and link the exact
upload file on each placement. Share only a verified public watch link with
viewers. Supply approved artwork separately when needed.

**Quick test** — In YouTube, start a new Instant chat without a selected skill.
Ask for the description of the finished “Who Starts It” lyric video using
only that title and MrDemonWolf as the artist. Expect the full approved footer,
five links and three final hashtags. Then ask for the social posts in that chat.
Expect four teasers with no invented release, links or YouTube footer. Check
guide access separately by requesting the version and its source.
To test the installed skill separately, use a plain chat outside the project
with only the skill selected. If its files are inaccessible, use the project
or attach its Markdown guide. A local export check proves only the local files.
