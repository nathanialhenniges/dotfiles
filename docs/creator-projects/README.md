# MrDemonWolf creator projects

| Open the instructions | Use it for | Optional project source |
|---|---|---|
| [YouTube](youtube.md) | Scripts, recording, thumbnails and upload copy | [YouTube Producer](guides/mrdw-youtube-producer.md) |
| [Twitch](twitch.md) | Stream prep, clip ideas and highlights | An approved stream outline |
| [Social Media](social-media.md) | Standalone posts, campaigns, replies and results | [Social Planner](guides/mrdw-social-post-planner.md) |

## Set up once

1. Open the matching instructions above and copy the text block. On GitHub, use the copy button on the block.
2. In the existing [ChatGPT project](https://help.openai.com/en/articles/10169521-projects-in-chatgpt), open **⋯ → Project settings → Instructions**. Replace the previous workflow, keep unrelated preferences and save.
3. For more detail, add the matching Markdown file to **Sources** once. On GitHub, open the file and select **Download raw file**. Skip it if the current copy is already there.
4. Open a fresh **Chat → Instant** in that project and try the test below its instructions. No skill selection, plugin or ZIP is required.

Keep **MrDemonWolf** for business. Use Default memory for that project and the three creator projects. Keep client and employer work in separate project-only spaces. Keep private profiles, account links, stream keys and protected emotes out of these files.

## Keep it current

After [agent setup](../../README.md#global-agent-instructions), Codex and Claude
use this checkout. When a guide changes, get the latest dotfiles and start a
fresh session. In ChatGPT replace only the changed instructions or source.
There is no automatic connection to the Git checkout.

## Make an edit in a connected app

Name the app, item and change. In a [project chat](https://help.openai.com/en/articles/10169521-projects-in-chatgpt) you can also select the app with **+**. A request to plan or draft stays in chat. A request to save or move something calls for an actual edit and a check of the result.

| Task | Example request |
|---|---|
| Notion | “Save these approved notes to the existing video card. Keep the status and publish date unchanged.” |
| Google Calendar | “Move just this Friday’s stream prep on my Twitch calendar to 4 PM Central. Keep the duration and reminders.” |
| Google Drive | “Update the recording checklist in the linked Google Doc. Keep sharing unchanged.” |

To check access without writing, ask **“Read only. Find the Social Post Planner in Notion and check which of my Twitch and YouTube calendars I can edit. Report only the planner title and calendar roles. Change nothing.”** A successful read checks visibility. Verify an actual edit by reopening the specific record.

App connections and [permissions](https://help.openai.com/en/articles/20001495-managing-app-permissions-in-chatgpt) are separate from Space access. If a chat lacks a tool, report exactly what is still pending. A calendar entry for production work leaves publication and broadcast settings alone.

### Verify Notion and Calendar writes in Instant

Open a fresh **Chat → Instant** in Social Media. Use the prompts from the live test below. Replace the angle-bracket placeholders, use the same unique test ID in both prompts, and choose two free calendar slots of equal length.

**Write and verify**

```text
Run a real connector smoke test in this chat. Using Notion, add exactly one draft to the existing Social Post Planner Posts database at <POSTS_DATABASE_URL>. Title it [TEST] Instant write check <TEST_ID>, Status Draft, and put “Temporary connector test. Do not publish.” in Post copy. Use only required properties and no publish date. Search for that exact title before creating. Then reopen the new row and give me its link and saved status.

Using Google Calendar, create one temporary single event named [TEST] Instant calendar edit <TEST_ID> on my Twitch calendar on <DATE>, <ORIGINAL_TIME_RANGE> America/Chicago. Mark it free, omit all attendees including me, add no Meet link, and send no notifications. Read it back, then edit that same existing event to <NEW_TIME_RANGE> Central. Read it back again and confirm once at the new slot and absent from the old slot. Give me the event link and event ID.

Use actual connectors. Do not publish, modify other entries, or remove either test item yet. If a write tool is unavailable, say which operation could not be done and still test the other app.
```

Open both links or read the records through the connectors separately. Confirm the Notion row’s title, caption, Draft status and blank publish time. Confirm that the same Calendar event ID appears once at the new time, is absent from the old slot, and has zero guests and no Meet link.

**Clean up in the same chat**

```text
Cleanup for the completed smoke test. Move only the exact Notion test row [TEST] Instant write check <TEST_ID> at <TEST_ROW_URL> to Trash (recoverable). Quietly remove only the exact temporary Twitch calendar event [TEST] Instant calendar edit <TEST_ID>, event ID <TEST_EVENT_ID>, at <DATE> <NEW_TIME_RANGE> America/Chicago. Verify the identifiers before acting. Do not notify anyone. Verify both items are gone from their active lists. Do not modify anything else.
```

Check both active lists again after cleanup.

In the live test, Instant saved and reopened the Draft row, moved a ten-minute event 15 minutes later, and removed both test items. A separate connector read confirmed the saved values and the cleared active lists.

## From a video to four posts

Stay in the YouTube or Twitch chat with the approved material. Ask **“Make the social posts for this video”** or **“Make the social posts for this clip.”** Use **“Just X and Bluesky”** to narrow the default X, LinkedIn, Instagram and Bluesky drafts.

For a calendar or follow-up, ask **“Give me the Social Media handoff.”** Paste that brief into Social Media. This keeps the approved facts together even when the new chat cannot see the video.

Keep the verified Drive package folder on the YouTube card and the exact upload file on each social placement. Identical exports can share a file. Use a verified public URL for viewers.

## Artwork

For a thumbnail or preview, attach the appropriate original separately.
Use the [approved wolf](assets/approved-transparent-wolf.png) as character art,
the [thumbnail example](assets/thumbnail-example-mobile-stream.png) for composition
and the [logo](assets/logo-main.svg) as the official mark. A Markdown file alone
does not supply an image.

## Other jobs

Open one guide and copy its opening instructions, or attach just that Markdown file to a chat. In a coding agent with repo access, point it at the same file.

| Job | Guide |
|---|---|
| Choose colors, type and approved artwork | [Brand Guide](guides/mrdw-brand-guidelines.md) |
| Edit a draft in my voice | [Voice Editor](guides/mrdw-humanizer.md) |
| Continue work in another chat | [Project Handoff](guides/mrdw-handoff.md) |
| Check a screen for usability and accessibility | [Interface Review](guides/mrdw-uiux-review.md) |
| Design a share image | [Link Preview Art](guides/mrdw-og-image.md) |
| Suggest an example hostname | [Wolf Demo URLs](guides/mrdw-random-wolf-url.md) |
| Review launch readiness | [Launch Review](guides/mrdw-launch-check.md) |

## Recover the archived Agent Den bundle

The nine Markdown guides above are current. To inspect the older skill packs,
artwork, exporter and tests without changing this checkout, run
`git worktree add --detach ../agent-den-archive ed24438` from the repository root.
See `docs/creator-skills.md` in that worktree for the original packaging steps.
The separate cross-platform skill edits are preserved in `bfeb243`.
