Set this project's Orca sidebar icon to the icon on its own public website, the same way WolfWave's is set (https://wolfwave.mrdemonwolf.dev/icon.png).

1. Find the project's public website. Check, in order: `gh repo view --json homepageUrl`, the `homepage` field in package.json, a `CNAME` file, the docs or site config, and README links. If there is no live website, stop and say so. Leave the icon alone.
2. Find a PNG icon on the live site. Read the homepage HTML for `<link rel="icon">` and `<link rel="apple-touch-icon">` PNGs and the web manifest's icons. Then try `/icon.png`, `/apple-icon.png`, `/apple-touch-icon.png`, `/favicon.png`, and `/android-chrome-192x192.png`. It must meet all of these:
   - https, at the site root, with a path that is one `name.png` segment (no folders, query, or hash). Orca rejects anything else.
   - Answers `200` with `content-type: image/png` and no redirect.
   - Square and at least 64px. Prefer the biggest, up to 512.
   If only a nested path like `/images/logo.png` exists, stop and report it. Do not download, upload, or copy any image.
3. Find this repo's Orca id: `orca repo list --json`, matching this checkout's path.
4. Dry run, then apply. Add `--shared-only` only if this repo has an `orca.yaml` committed on its default branch. That flag switches setup to "orca.yaml only".
   ```
   ELECTRON_RUN_AS_NODE=1 /Applications/Orca.app/Contents/MacOS/Orca ~/.local/share/orca-tools/orca-repo-icon.cjs --repo id:<repo-id> --url <icon-url> --dry-run
   ELECTRON_RUN_AS_NODE=1 /Applications/Orca.app/Contents/MacOS/Orca ~/.local/share/orca-tools/orca-repo-icon.cjs --repo id:<repo-id> --url <icon-url>
   ```
5. Confirm with `orca repo show --repo id:<repo-id> --json` that `repoIcon.src` is the icon URL.

Rules: change only this repo's Orca settings. Never edit Orca's database files or drive Orca's GUI. There are no file changes, so nothing to commit. Report the website, the icon URL and its size, and the before and after icon.
