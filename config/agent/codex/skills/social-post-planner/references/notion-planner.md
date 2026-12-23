# Notion Social Post Planner

Use the existing Social Post Planner under Creator → Content. The creator
profile has its links. Never create a second planner or database.

## Before any write

1. Fetch the live database schema through the Notion connector and read the
   connector's Markdown specification. The live schema wins over this file; if
   a property or option below is missing or renamed, follow the live schema and
   tell Nathanial what differs.
2. Search existing rows for the same idea before adding one: match on project,
   topic, hook and platform, not only the exact title. Reuse and revise a match
   instead of duplicating it.
3. Before revising a draft, read its current row so edits build on the saved
   version.
4. Save only what Nathanial asked to save. Unapproved ideas can be saved as
   Draft when he asks for planner entries; otherwise keep them in chat.

## One row per placement

For promotions, use the [media linking rules](media-and-planner.md) to connect each placement to its exact asset.

Each row is one platform placement. Platforms may share one media asset, but
each row gets its own caption written for that platform. Link the shared asset
in each row instead of duplicating files.

## Properties

| Property | Use |
|---|---|
| Post | Short working title: project plus hook, e.g. "WolfWave !sr demo" |
| Project | ConPaws, WolfWave, AI & Development, Twitch, My Stack, Website, Open Source, Personal Brand |
| Platform | The single platform for this row |
| Placement | Feed post, long-form post, thread, reply, Reel, Story, Short, carousel, Group post, and so on |
| Priority | Today, Next, Backlog |
| Status | See the workflow below |
| Effort | Easy (text or existing asset), Moderate (screenshot or simple graphic), Production (recording or edited video) |
| Goal | Reach, Replies, Bookmarks, Traffic, Followers. Pick the one that matters most |
| Post copy | The final caption for this platform, hashtags at the end |
| Media idea | What to show: screenshot, recording, diagram, VTuber clip |
| Artwork Drive / Video Drive | Use the exact verified file for the matching media type when that property is used. Leave the other blank unless both are needed. |
| Asset URL | Exact verified export for this placement. The same file can also appear in Video Drive or Artwork Drive if the live schema calls for both. |
| ImageGen prompt | Optional prompt; a prompt is not a finished asset |
| Publish time | Only a date and time Nathanial approved, America/Chicago |
| Post URL | The live post link, added after publication |
| Notes | Sources checked, open questions, platform rule checks |
| Video / YouTube URL | Relation to the YouTube Videos card and its URL when a post promotes a video |

## Status workflow

| Status | Meaning |
|---|---|
| Draft | Idea or caption in progress |
| Needs info | Missing a fact, asset, link, group or decision; say what in Notes |
| Needs review | Caption and media direction ready for Nathanial. If the live schema has no such option, use Draft and say so in Notes |
| Approved | Nathanial approved it |
| Scheduled | Nathanial confirmed it is scheduled in the platform or a scheduler |
| Published | A live post URL exists in Post URL |
| Skipped | Deliberately not posting |

Never move a row to Approved, Scheduled or Published without Nathanial's
confirmation or direct evidence. A planned time is not a scheduled post.

## Relations

Preserve existing Video relations and YouTube URLs. For a YouTube promotion,
read the existing video card for approved facts, title and date. Link the row
to that card and use the verified watch URL for viewers. Keep production status
on the card, and captions and placement status in this planner. For a standalone
Twitch clip without a related YouTube video, leave both YouTube fields blank.
Never create a YouTube card solely to fill a relation.

## When Notion is unavailable

Say so, keep the drafts in chat in a paste-ready table with the same columns,
and do not claim anything was saved.
