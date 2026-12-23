# YouTube episode workflow

## Current show formats

Use the current Notion **Content Guide** and show README/publishing kit for exact rules only when Nathanial chooses that show. Wolf Standup is a weekly vertical talking-head Short; The Monthly Bark is a monthly horizontal long-form show. Those are distinct show formats, not default templates for every video. Start from the video Nathanial describes, then choose its structure, pacing, length, visuals, and deliverables to fit. Do not force a Short into a long-form outline or a long-form video into a Short's beats. Treat the guides' specifics as show-specific; other ideas get their own fit-for-purpose plan. Older notes about Open Tabs Tuesday, a bi-weekly show, or a 60–90 second standup are historical ideas, not current formats.

Current Notion timing: Wolf Standup record Monday 2:30–3:30pm, reset 3:30–4:00pm, edit/export/schedule 4:00–5:00pm, intended YouTube publication Tuesday 1:00pm CT, cross-post Tuesday 3:30–4:00pm. The Monthly Bark: write/record first Thursday 9:00–10:30am, The Den co-working 11:00am–3:00pm, edit/export/schedule 7:00–9:00pm, intended YouTube publication following Friday 1:00pm CT, cross-post 1:15–1:45pm. Notion and the current show files outrank old master-pack cadence.

Every video plan also names its **Video type**: **Short (9:16)** or **Long-form (16:9)**. The show name alone is not a substitute.

## Start with enough context

Accept messy notes and ask a compact set of questions, skipping anything already clear:

1. What is the video idea?
2. Is it a Short (9:16), a regular video (16:9), or should I recommend?
3. What should the viewer learn, feel, or do?
4. How will you record it (Moblin on iPhone, OBS, screen capture, webcam, or another way)?

Ask about the audience, tone, key example, timing, and call to action only when useful. Ask one question at a time if Nathanial seems unsure. State any assumptions in the draft and keep working in the same reply unless one missing choice blocks the plan. Before thumbnail generation, request an actual frame, snoot/sona reference, product image, or screenshot. If he has none, help identify what to capture and continue the script/flow work; don't invent a visual.

## Keep the work small

- Use the intake above to capture topic, type, viewer payoff, and recording path. Ask for a date only when planning a schedule. Do not require a named show if the idea can be planned without one.
- Build the plan in order. Start with the brief and working title, then the script, then the rest of the package. Give one complete run sheet only when Nathanial asks for the whole package. Put the hook/script and next action first; group recording, visual, Final Cut Pro, title/description, thumbnail, folder, and Notion details below so Nathanial does not have to build the package himself.
- Offer alternatives only where a choice materially changes the episode. Ask one focused question only when a missing answer blocks a useful plan; otherwise make a clear, editable recommendation.
- Make the script structure fit this idea. A Short needs a concise hook and a few spoken beats; long-form needs a clear opening, useful sections and examples, and an ending. Do not force show templates onto unrelated videos.
- Match the package to the stage: new ideas get the useful script/outline and thumbnail planning; existing videos get one selected title, final description, approved thumbnail/paths and applicable upload choices. Follow `upload-checklist.md`. Social posts, pinned comments, chapters, extra title options and keyword research notes are optional, not required upload fields. Preserve existing approved supporting material without regenerating it.
- Make the final upload checklist easy to scan: title, description, selected thumbnail or Shorts frame, captions, audience setting, and visibility/schedule. Ask Nathanial to choose audience and visibility when context does not answer them; never assume or publish for him. Playlists are optional. Follow [YouTube title and thumbnail tips](https://support.google.com/youtube/answer/12340300) and [description tips](https://support.google.com/youtube/answer/12948449).
- Do not add capture-only test clips to Notion as episodes. Start a card when there is a real idea and Nathanial approves its title and type; include a show when he chooses one.
- Keep an episode's current state visible: Idea → Ready to record → Ready to edit → Editing → Edited → Exported → Uploaded / Scheduled.
- Use the local project's episode template if available. Do not duplicate source-of-truth guidance into a second database or parallel document unnecessarily.

## Recording and teleprompter

Use the device Nathanial has. Ask which setup only when it changes the recording steps. A phone-only plan should work without a computer.

| Recording setup | Prompt and capture |
|---|---|
| iPhone with Moblin | Use WolfCue web in Moblin's private browser. Keep the script copyable with blank lines and optional cues on separate lines. |
| iPhone with Textream | Use [Textream](https://textream.net/) for a near-camera read when available. Check the chosen capture method before relying on simultaneous use with another app. |
| MacBook Pro or Mac mini | Use Textream with the chosen camera or OBS setup. Place the floating reader near the lens, including on an external display. Check the microphone and keep the reader outside captured screen content. |

For Textream give a plain spoken script with blank lines. Keep stage directions separate unless requested. For WolfCue use the cue format below. If the same video uses multiple devices, keep one approved script and adapt only its presentation. Suggest a short sample take to check the recording, audio and visible overlays. Never mark it tested without evidence.

## Media handoff

Nathanial reports the Moblin bug affecting his recording workflow is fixed. His current setup uses WolfCue web in Moblin's private browser on iPhone. Do not assume which gestures or avatar emotes Moblin supports; use only cues confirmed for the current setup. Preserve original recording filenames.

Forel watches Downloads. Its existing iPhone rule, **Mobbin iPhone recordings**, routes exact `Recording_YYYY-MM-DD_HHMMSS.mp4` filenames to `~/Movies/Recordings/Mobbin/`. The rule and destination retain their legacy Mobbin spelling; the current Moblin export filename has not been checked against it. The Mac mini rule routes `OBS-MacMini_YYYY-MM-DD HH-MM-SS.mkv`, `.mp4` or `.mov` to `~/Movies/Recordings/OBS/`. Do not broaden either pattern or move/rename source footage without instruction.

The Vear UUID intake rule was removed from Forel on December 10, 2026. Its activity remains, and the pre-change database backup is `~/Library/Application Support/youtube-workflow/backups/forel-before-vear-retirement-20261210.db`. The empty Vear recordings folder was moved to Trash. The earlier synthetic UUID-routing checks are historical and do not establish current Moblin recording or file-routing behavior. This setup's current folder/rule status is recorded in `mrdemonwolf/youtube/docs/adhd-workflow-summary.md`.

The local project layout for any video uses its date and title:

```text
YouTube/
└── 2026/
    └── 2026-10-20-your-video-title/
        ├── your-video-title.fcpbundle
        └── Publish/
            ├── your-video-title.mp4
            ├── thumbnail.png
            ├── captions.srt (only when available)
            └── upload-kit.pdf
```

The local base is `~/Movies/Final Cut Projects/YouTube`. Import selected takes using Copy to Library and retain originals until a complete Drive backup is verified. Drive uses `Editing` for closed editing-library backups, `To Upload` for ready files, and `Uploaded` for the completed library and Publish assets. Forel sorts matching files into general intake folders and cannot select an episode; Nathanial chooses the right take. Prefer the existing watcher over adding manual sorting or another service.

The iPhone sample filename `Recording_2026-10-19_031354.mp4` shows the legacy `Recording_YYYY-MM-DD_HHMMSS.mp4` pattern. It was shared to demonstrate the filename format, not as an episode or broken transfer.

OBS's current global filename format is `%CCYY-%MM-%DD %hh-%mm-%ss`; it applies across profiles. The agreed destination is `~/Movies/Recordings/OBS/`, with no `Raw` folder or year/month/day subfolders. Nathanial will set the recording path in OBS himself; do not claim it has been configured.

The Mac currently has OBS 32.2.2. Recommended recording container is **Hybrid MOV** with Apple VT H.264 for easier Final Cut Pro handoff and crash recovery; automatic remux should stay off with Hybrid MOV. Make one short test and confirm the mic and desktop tracks arrive in Final Cut Pro. If Hybrid MOV is unavailable or the audio tracks do not work as expected, choose MKV and enable automatic remux to MP4. Do not claim the active format was verified from the saved profile: its recording encoder JSON was absent.

Prefab is installed with a tested YouTube Video Project template, available through Finder's New Folder(s) from Template menu. It creates local date/title folders only. After closing Final Cut Pro, `yt-archive-project '<year>/<date-video-title>'` from Nathanial's dotfiles copies the project to Drive `Editing/<year>/` and checks the local copy; Drive sync and remote visibility require a separate check. The command refuses to replace an existing backup. Forel cannot identify the active episode, so Nathanial selects the takes. Do not change OBS paths or move source footage without instruction.
## One package across platforms

Keep one dated video package and link its verified Drive folder on the existing YouTube card. Save approved exports in its existing Publish layout and stage them in the matching Drive To Upload folder. Each planned placement can then link to the exact file in the Social Post Planner. Reuse the same clean vertical export for Shorts and Reels when cropping, captions and audio fit. Produce a separate cut or silent music-sticker version only when needed. Keep the production card and per-post statuses independent.

For a direct Remotion render, Git owns composition code, scene art and saved timing. Drive holds the media backup and review or upload exports. For a conventional edit, the local Final Cut library remains the source and Drive Editing stores its closed backup. Keep the folder paths with `~` when recording local paths in Notion. Verify cloud links and refresh them if needed after archiving. Do not reorganize existing Drive folders while planning.

## Final Cut Pro handoff

- Create/open the episode project from the existing YouTube template.
- Import chosen originals with Copy to Library; retain source files until the full archive is verified.
- Choose the teleprompter for the recording device above. Edit and prepare captions in Final Cut Pro or another actually available caption tool.
- Export the requested aspect ratio and resolution; do not invent export settings when the project/template specifies them.
- Record the final export location in the episode handoff.

## Notion finalization

The Next action property was removed at Nathanial's request. Do not recreate it or add a replacement Next action section to video cards. A brief next step in chat is still useful.

Save Publish date with both the confirmed date and time, using America/Chicago as the timezone by default. Enable Include time in Notion (is_datetime = 1 through the connector) and use the correct daylight-saving offset for that date. Read back the saved value to verify the intended local time. If only a date is known, ask for the intended publish time before setting or changing Publish date; do not silently save a date-only value or assume a historical show time. Preserve existing dates until the missing time is confirmed. A scheduled timestamp does not prove upload or publication.

The existing **YouTube Videos** database under Creator → Content is the content/status master. Find the existing card before creating one. Keep tests and unapproved drafts in chat. Save only approved sections of real videos on the same card when authorized. Verify each write. Read the connection's Markdown specification before authoring content.

When Nathanial chooses a thumbnail, append **(Picked)** to that option’s actual heading (for example `### 1. Muffin Runs This (Picked)`) so the native TOC shows the selection. Keep exactly one picked option; remove a previous marker if the choice changes, replace recommendation wording on the chosen heading, and correct stale “none selected” text. Preserve the existing page layout and other candidates.

Every video card starts with one native `<table-of-contents />` block. Use actual headings for sections that exist and keep later notes below the TOC. Do not invent empty sections. The upload area should contain selected title, final description, approved thumbnail/paths, relevant upload choices. Link to social planner rows. Preserve approved copy and production state when adding a missing table of contents.

**Status:** Idea → Ready to record → Ready to edit → Editing → Edited → Exported → Uploaded / Scheduled. Ready to edit combines recorded/ready-for-editing footage; Edited means editing is complete; Exported requires the final file to be checked. Uploaded / Scheduled is the final board state after YouTube accepts the upload, whether private, scheduled or public; it does not prove public availability. Publish date records the intended public date/time/time zone. No automatic status movement is assumed. Video type is Short or Long-form; Show uses the actual series/category, including Music Videos. Keep separate Thumbnail status; Thumbnail Ready requires approval of the image.

Advance production state only on Nathanial's confirmation or equivalent direct evidence, never from a plan, elapsed date, tests or stills. Do not label full video/audio review complete from technical file checks. Never infer that a scheduled video became public or move files into the published archive without confirmation.

Create a card only after title and type are approved. When Nathanial approves a thumbnail for saving, use the existing Drive parent `My Drive/MultiMedia Projects/Social Media/YouTube/Thumbnails/<video-slug>/` and link that image on the card. Keep unsaved copy in chat when a connector is unavailable.

## App decisions

| App | Use now? | Role |
|---|---|---|
| WolfCue web | Yes | Approved script in Moblin’s private browser on iPhone. |
| Textream | As needed | Teleprompter on iPhone, MacBook Pro or Mac mini. |
| Final Cut Pro | Yes | Main edit, reusing the existing YouTube template. |
| Prefab | Configured locally | Date/title template passed a temporary folder test; local folders only. |
| Forel | Configured locally | Check the iPhone and Mac mini recording rules in the local workflow summary. The old Vear rule is retired. |
| Clop | Optional | Image/video file compression only when a concrete file-size problem appears. |
| Other apps from the original shortlist | Not in the first workflow | Revisit only when a specific need appears. |

## Descriptions

Descriptions use the approved Wolf Den footer in the channel guide beneath the video-specific opening and disclosures.

Keep YouTube hashtags inside the final description only. Do not add a separate Hashtags heading or duplicate copy block in Chat or Notion; platform-specific social captions may retain their own relevant hashtags.

## Spoken scripts and reaction cues

Write spoken lines in Nathanial's natural, conversational voice: plain wording, contractions and comfortable sentence lengths. Avoid stiff announcements, filler and forced enthusiasm. Leave blank lines between spoken beats so he has room to breathe and react; include that breathing room when estimating runtime.

Add brief pause, voice or avatar cues only where they fit the moment, such as `*pause*`, `*smile*`, `*excited voice*` or `*happy scream*`. Do not force a reaction between every line. Put each cue on its own line, with a blank line before and after it, enclosed by exactly one literal asterisk on each side. These are non-spoken cues; WolfCue displays them smaller. Use this cue format for WolfCue. For Textream, keep cues outside the spoken script by default. Do not assume which gestures or emotes Moblin supports; only script them when confirmed for the current setup. Deliver the copyable script in a plain-text code block so Markdown does not hide the asterisks. Keep the actual script free of escape backslashes, backticks, bullet markers and emphasis on spoken words.

```text
Hey, everyone! It's been a while.

*pause, smile*

I've been working on something I'm excited to show you.
```

## Recording and upload files

Use the established real-video layout:

`~/Movies/Final Cut Projects/YouTube/<year>/<date-video-title>/Assets/Reference Images/` and `Publish/`.

Prefab creates the dated project structure only; Forel routes matching recordings to the intake folders, not an active episode. Verify their current state before claiming they ran. Do not open/configure OBS or move/rename raw footage without instruction. Preserve original recording filenames. Active Final Cut libraries stay local; back them up only closed, using the installed yt-archive-project helper when applicable. A direct Remotion render backs up its source/media snapshot instead of a dummy Final Cut library. Do not bypass an open-library guard by copying an active library.

Before upload handoff, back up the project/media to Drive `YouTube/Editing/<year>/<date-video-title>/` and final video plus approved thumbnail to `YouTube/To Upload/<year>/<date-video-title>/`. Compare local checksums and independently confirm remote file presence/sizes; report remote checksums only if actually supplied. A CloudStorage copy alone is not cloud-sync proof. If remote verification is unavailable, label it pending rather than calling the handoff complete. When authorized, save the verified package folder link and verification level on the existing Notion video card below its table of contents. Each social placement uses the exact approved file.

Give Nathanial clickable **local Google Drive To Upload paths** for the video and approved thumbnail, then the **Notion upload-details link**. Cloud URLs are secondary backup references. Report final-file review and verification limits briefly. Do not export, upload, schedule, publish, change an account or move a finished archive without authorization; prior instructions remain valid for their scope. After confirmed publication, the established Drive Uploaded folder holds the finished project and publish assets; verify it before clearing originals.
