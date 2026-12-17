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
| Artwork Drive / Video Drive | Verified Drive links only |
| Asset URL | Verified link to the final exported asset |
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

Preserve existing YouTube Videos relations and URLs. When a post promotes a
video, read its YouTube video card first: it is the source of truth for the
approved title, facts and publish date. Keep video production
status on the YouTube card and social status in this planner. When a post
promotes a video, relate the row to its YouTube card; the video card links to
the planner rows instead of holding social copy.

## When Notion is unavailable

Say so, keep the drafts in chat in a paste-ready table with the same columns,
and do not claim anything was saved.
