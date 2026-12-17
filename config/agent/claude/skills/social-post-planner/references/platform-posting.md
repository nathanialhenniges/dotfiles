# Platform posting notes

Checked 2026-12-17. Platforms change often: recheck the linked official page or
the signed-in composer before relying on a limit or feature. "Reported" means
press or third-party coverage only, not an official page. help.x.com blocks
automated checks, so X help details came from its official pages as indexed by
search; confirm them in the composer.

## X

| Fact | Value | Source |
|---|---|---|
| Standard post | 280 weighted characters; each URL counts as 23; emoji count as 2 | [Counting characters](https://docs.x.com/resources/fundamentals/counting-characters) |
| Premium long posts | Up to 25,000 characters | [X Premium help](https://help.x.com/en/using-x/x-premium-how-to) |
| Video | Standard 140 s / 512 MB. Premium up to 4 h / 16 GB on web and iOS | [Longer videos](https://help.x.com/en/using-x/premium-longer-videos) |
| Articles | Premium and Premium+ | [Articles](https://help.x.com/en/using-x/articles) |
| Alt text | Images only, up to 1,000 characters | [Image descriptions](https://help.x.com/en/using-x/picture-descriptions) |
| Reply prioritization | Premium tiers get it, Premium+ the most; no figures published | [X Premium](https://help.x.com/en/using-x/x-premium) |
| Communities | Shutdown reported April 2026. Do not plan Community posts | Reported (TechCrunch, 2026-04-23) |
| Creator payouts | Revenue Sharing reportedly closed 2026-09-07; Original Content Rewards has its own eligibility. Never promise payouts | [Original Content Rewards](https://help.x.com/en/using-x/original-content-rewards) |
| Scheduling | Documented for ads.x.com; the regular web composer is not officially documented. Verify in the composer | [Scheduled posts (ads)](https://help.x.com/business-and-advertising/scheduled-tweets) |

**How For You ranking is described** ([xai-org/x-algorithm](https://github.com/xai-org/x-algorithm), README updated 2026-10-26): a model predicts each viewer action (like, reply, repost, quote, share, link or profile click, dwell time, video watch, follow) and combines them with weights; not-interested, mute, block and report weigh negatively. Author diversity decay spaces out one author's posts, out-of-network posts are discounted, and posts older than about 48 hours drop out of For You. The README names no Premium or verified boost.

## Bluesky

| Fact | Value | Source |
|---|---|---|
| Post length | 300 graphemes | [post lexicon](https://github.com/bluesky-social/atproto/blob/main/packages/api/lexicons/app/bsky/feed/post.json) |
| Images | Up to 4, 2 MB each, alt text | [images lexicon](https://github.com/bluesky-social/atproto/blob/main/packages/api/lexicons/app/bsky/embed/images.json) |
| Video | MP4 up to 300 MB, alt text, caption tracks. Reported up to 10 min | [video lexicon](https://github.com/bluesky-social/atproto/blob/main/packages/api/lexicons/app/bsky/embed/video.json) |
| Hashtags | Inline #tags are clickable; use one or two relevant tags | post lexicon |
| Link cards | External link-card embeds | [Creating a post](https://docs.bsky.app/docs/tutorials/creating-a-post) |
| Discovery | Starter packs (up to 150 people, 3 feeds) and custom feeds | [Starter packs](https://bsky.social/about/blog/06-26-2024-starter-packs) |
| Scheduling | No native scheduler; drafts exist | Reported (TechCrunch, 2026-02-09) |

## LinkedIn

| Fact | Value | Source |
|---|---|---|
| Post / article | 3,000 characters per post; articles up to 125,000 | [Posting](https://www.linkedin.com/help/linkedin/answer/86780) |
| Document posts | PDF, PPT(X), DOC(X); 100 MB, 300 pages. Good for step-by-step carousels | [Documents](https://www.linkedin.com/help/linkedin/answer/97459) |
| Video | 3 s to 15 min, up to 5 GB | [Video](https://www.linkedin.com/help/linkedin/answer/a7486279) |
| Scheduling | Clock icon in the composer, up to 3 months ahead | [Schedule posts](https://www.linkedin.com/help/linkedin/answer/a1347212) |
| Images | Alt text supported; at least 552×276 px | [Photos and video](https://www.linkedin.com/help/linkedin/answer/a527229) |

Personal profile for lessons and experience; the MrDemonWolf company page for
company announcements. Do not cross-post identical copy to both.

## Instagram

| Fact | Value | Source |
|---|---|---|
| Caption | 2,200 characters | [IG media API](https://developers.facebook.com/docs/instagram-platform/instagram-graph-api/reference/ig-user/media) |
| Hashtags | Use at most 5. The API still says 30; a 5-tag cap is reported | Conflicting; 5 is safe |
| Reels | 3 s to 15 min via API; longer in-app reported | IG media API |
| Image ratio | 4:5 to 1.91:1; 3:4 also supported | IG media API |
| Alt text | Feed images only | IG media API |
| Links | Caption URLs are not clickable. Use a Story link sticker or the bio link | [Meta guide to posts](https://business.facebook.com/business/learn/lessons/make-ig-posts), [Stories](https://business.facebook.com/business/learn/lessons/instagram-stories) |
| Scheduling | Meta Business Suite plans and schedules eligible Instagram and Facebook content; availability varies by account | [Meta guide to posts](https://business.facebook.com/business/learn/lessons/make-ig-posts) |
| Trial Reels | Shown to non-followers first; useful for testing | [Trial Reels](https://creators.instagram.com/blog/instagram-trial-reels) |

## YouTube Shorts

Up to 3 minutes, vertical or square ([Shorts](https://support.google.com/youtube/answer/15424877)). Set a Related video to send viewers from a Short to a long video or stream. Shorts covers are 9:16 (2160×3840), set in Studio; video thumbnails 16:9 ([thumbnails](https://support.google.com/youtube/answer/72431)). Hand YouTube uploads to the YouTube Producer skill.

## TikTok

Caption up to 2,200 characters ([Content Posting API](https://developers.tiktok.com/doc/content-posting-api-reference-direct-post)). Maximum video length varies by account; check the app. Link rules are unverified. Confirm account access before planning TikTok posts.

## Twitch

Clips are short highlights of seconds to about a minute; check the current length options when cutting one ([Clips API](https://dev.twitch.tv/docs/api/clips)). Use the dashboard schedule for announced streams. Creator Camp advises goal-focused titles, a category that fits the stream, and a regular schedule ([Creator Camp](https://www.twitch.tv/creatorcamp/en/)). Share clips off Twitch to reach new viewers. Longer clips and auto-clips were announced, not confirmed live.

## Facebook

- **Page or profile:** a short native post with one link, image or video. Meta Business Suite plans and schedules eligible Page posts; verify in the composer.
- **Group:** use only a named group whose current rules allow the promotion; record the group and its rule check in Notes, or leave the row at Needs info ([Meta guide to groups](https://business.facebook.com/business/learn/lessons/create-a-group)).

Facebook limits were not researched on 2026-12-17; check the composer.

## Other platforms

For a platform not covered here, keep the post native to it, follow its current composer and help pages, and say its rules were not checked here. Threads is not used.

## Do not state as fact

These are common claims with no official support. Leave them out or label them unverified:

- Fixed Premium reach multipliers on X.
- "X penalizes links" or "always put links in the reply". X denies a penalty and independent data conflicts; test it instead of asserting it.
- "One report cancels N likes".
- Ideal posting times, "first-hour engagement windows" or magic hashtag counts.
- Bluesky "max 8 hashtags" (that is a separate metadata field).
