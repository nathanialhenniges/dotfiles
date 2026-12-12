// Point an Orca repo's sidebar icon straight at a PNG on the project's website.
// Usage (from any shell):
//   ELECTRON_RUN_AS_NODE=1 /Applications/Orca.app/Contents/MacOS/Orca ~/.local/share/orca-tools/orca-repo-icon.cjs \
//     --repo id:<repo-id> --url https://example.com/icon.png [--shared-only] [--dry-run]
//
// Orca's Settings screen only offers Google's favicon service, emoji, GitHub avatars, or an
// uploaded copy. Its runtime `repo.update` call also accepts an https PNG under the "github"
// image source, as long as the path is a single `name.png` segment. That's what this uses.
// --shared-only also sets the setup command source to "orca.yaml only".
const CLIENT = "/Applications/Orca.app/Contents/Resources/app.asar.unpacked/out/cli/runtime/client.js";
const { RuntimeClient } = require(CLIENT);

const args = process.argv.slice(2);
const flag = (name) => {
  const i = args.indexOf(name);
  return i >= 0 ? args[i + 1] : undefined;
};
const repo = flag("--repo");
const url = flag("--url");
const sharedOnly = args.includes("--shared-only");
const dryRun = args.includes("--dry-run");
if (!repo || !url) {
  console.error("Usage: --repo <selector> --url https://host/name.png [--shared-only] [--dry-run]");
  process.exit(2);
}

(async () => {
  const parsed = new URL(url);
  if (parsed.protocol !== "https:" || parsed.username || parsed.password || !/^\/[^/?#]+\.png$/i.test(parsed.pathname) || parsed.search || parsed.hash) {
    throw new Error(`Orca only accepts https URLs whose path is one "name.png" segment, got ${url}`);
  }
  const res = await fetch(url, { redirect: "manual" });
  const type = res.headers.get("content-type") || "";
  if (res.status !== 200 || !type.startsWith("image/png")) {
    throw new Error(`${url} answered ${res.status} ${type}, expected 200 image/png with no redirect`);
  }

  const client = new RuntimeClient();
  const before = (await client.call("repo.show", { repo })).result.repo;
  const updates = {
    repoIcon: { type: "image", source: "github", src: url, label: parsed.hostname },
  };
  if (sharedOnly) {
    updates.hookSettings = { ...before.hookSettings, commandSourcePolicy: "shared-only" };
  }
  console.log(`repo: ${before.displayName || before.name || repo} (${before.path})`);
  console.log(`before: icon=${JSON.stringify(before.repoIcon)} commandSource=${before.hookSettings?.commandSourcePolicy}`);
  if (dryRun) {
    console.log(`dry run, would send: ${JSON.stringify(updates)}`);
    return;
  }
  await client.call("repo.update", { repo, updates });
  const after = (await client.call("repo.show", { repo })).result.repo;
  console.log(`after:  icon=${JSON.stringify(after.repoIcon)} commandSource=${after.hookSettings?.commandSourcePolicy}`);
  if (after.repoIcon?.src !== url) throw new Error("Orca did not keep the icon URL");
})().catch((error) => {
  console.error(`error: ${error.message}`);
  process.exit(1);
});
