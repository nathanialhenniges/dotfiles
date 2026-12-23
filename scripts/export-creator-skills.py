#!/usr/bin/env python3
"""Export the portable creator skills with the standard library. No account access."""

from __future__ import annotations

import argparse
import json
import re
import zipfile
from pathlib import Path

# Published IDs stay stable even when the visible names or local commands change.
SKILLS = {
    "mrdw-youtube-producer": "youtube-producer",
    "mrdw-social-post-planner": "social-post-planner",
    "mrdw-brand-guidelines": "mrdw-brand-guidelines",
    "mrdw-humanizer": "humanizer",
    "mrdw-handoff": "handoff",
    "mrdw-uiux-review": "uiux-review",
    "mrdw-og-image": "mrdemonwolf-og-image",
    "mrdw-random-wolf-url": "random-wolf-url",
    "mrdw-launch-check": "launch-check",
}

VOICE = """---
name: mrdw-humanizer
description: Edit supplied prose in the author's own voice while preserving facts, meaning and formatting.
license: MIT
---

# Voice Editor

Return one polished version first. Match the supplied writing sample and audience.
Cut filler, empty praise and forced rhythms. Keep the author's uncertainty,
opinions and humor. Preserve names, numbers, dates, quotes, citations and links.
Never invent experience or claim to detect authorship.

For a detailed edit use the [writing examples](references/writing-patterns.md).
Edit prose only. Preserve code, commands, frontmatter and file paths. Give an
audit or alternatives only when requested. Keep the bundled MIT attribution.
"""


def skill_files(source: Path, skill_id: str) -> dict[str, bytes]:
    """Read only the files used by these nine skills. Never include private profiles."""
    files = {}
    for path in sorted(source.rglob("*")):
        name = path.relative_to(source).as_posix()
        if path.is_symlink() or path.name == "creator-profile.md":
            raise ValueError(f"Unexpected private or linked file: {name}")
        if not path.is_file() or any(part.startswith(".") for part in Path(name).parts):
            continue
        if (name in {"SKILL.md", "LICENSE", "LICENSE.txt", "agents/openai.yaml", "workflow.md"}
                or name.startswith("references/") and path.suffix == ".md"
                or name.startswith("assets/") and path.suffix in {".svg", ".png"}):
            # Gemini accepts text attachments with a .txt extension.
            files["LICENSE.txt" if name == "LICENSE" else name] = path.read_bytes()

    text = files["SKILL.md"].decode()
    header, body = text[4:].split("\n---\n", 1)
    match = re.search(r"^name: ([a-z0-9-]+)$", header, re.M)
    if not text.startswith("---\n") or not match or not re.search(r"^description: \S", header, re.M):
        raise ValueError(f"Check the frontmatter in {source}/SKILL.md")
    command = match[1]
    if skill_id == "mrdw-humanizer":
        # Upstream releases use different headings. Keep the examples without their output protocols.
        start = re.search(r"^## (?:A\. Staging|CONTENT PATTERNS)", body, re.M)
        end = re.search(r"^## (?:When not to act|DETECTION GUIDANCE)", body, re.M)
        if not start or not end or start.start() >= end.start():
            raise ValueError("Review the new upstream Humanizer pattern sections")
        files["references/writing-patterns.md"] = (
            "# Writing examples from Humanizer by Siqi Chen\n\n" + body[start.start():end.start()].strip() + "\n"
        ).encode()
        text = VOICE
    else:
        text = text.replace("name: " + command + "\n", "name: " + skill_id + "\n", 1)
    files["SKILL.md"] = text.encode()
    ui = files["agents/openai.yaml"].decode().replace("$" + command, "$" + skill_id)
    if "$" + skill_id not in ui or "products:" in ui:
        raise ValueError(f"Check the prompt and platform policy for {skill_id}")
    for icon in ("icon_small", "icon_large"):
        asset = json.loads(re.search(rf"^  {icon}: (.+)$", ui, re.M)[1]).removeprefix("./")
        if asset not in files:
            raise ValueError(f"Missing icon {asset} for {skill_id}")
    files["agents/openai.yaml"] = ui.encode()
    return files


def archive(destination: Path, files: dict[str, bytes], prefix: str = "") -> None:
    """Stable metadata avoids binary churn and unreadable 0600 ZIP entries."""
    destination.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(destination, "w") as output:
        for name, data in sorted(files.items()):
            info = zipfile.ZipInfo(prefix + name)
            info.create_system = 3
            info.external_attr = 0o100644 << 16
            output.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(destination) as check:
        if check.testzip() or set(check.namelist()) != {prefix + name for name in files}:
            raise ValueError(f"Invalid export: {destination}")


def guide(destination: Path, files: dict[str, bytes]) -> None:
    """Flatten text into a single readable project source with no dangling local links."""
    main = files["SKILL.md"].decode().split("\n---\n", 1)[1].strip()
    sections = [main, "Use the sections below as needed. This document supplies guidance only. "
                "Check actual access to artwork, tools and accounts. Keep drafts in chat when tools are unavailable."]
    for name, data in sorted(files.items()):
        if name != "SKILL.md" and name.endswith(".md") and not name.endswith("creator-profile.md"):
            sections.append(f"## {name}\n\n{data.decode().strip()}")
        if name == "LICENSE.txt":
            sections.append(f"## {name}\n\n{data.decode().strip()}")
    text = re.sub(r"\[([^\]]+)\]\((?:references/)?([\w-]+\.md)\)", r"\1", "\n\n".join(sections))
    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_text(text + "\n", encoding="utf-8")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path, help="Directory for web/, claude/ and guides/")
    parser.add_argument("--skill-id", choices=SKILLS)
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1] / "config/agent/codex/skills"
    if not root.is_dir():
        parser.error("Use the dotfiles copy of this exporter or run package-skills.py in the source repository.")
    for key, folder in SKILLS.items():
        if args.skill_id and key != args.skill_id:
            continue
        files = skill_files(root / folder, key)
        archive(args.output / "web" / (key + ".zip"), files)
        archive(args.output / "claude" / (key + ".zip"), files, key + "/")
        guide(args.output / "guides" / (key + ".md"), files)
        print(key)
    print(f"Exported to {args.output.resolve()}")


if __name__ == "__main__":
    main()
