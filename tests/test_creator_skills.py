"""Exercise the actual public export and both archive layouts without an account."""

from pathlib import Path
import re
import runpy
import subprocess
import sys
import tempfile
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
EXPORTER = ROOT / "scripts/export-creator-skills.py"
SKILLS = runpy.run_path(str(EXPORTER))["SKILLS"]


class CreatorSkillsTest(unittest.TestCase):
    def test_project_instructions(self):
        folder = ROOT / "docs/creator-projects"
        channel = ROOT / "config/agent/codex/skills/youtube-producer/references/channel-guide.md"
        footer = channel.read_text().split("## Shared YouTube description footer")[1]
        footer = footer.split("```text\n")[1].split("\n```")[0]
        for project in ("youtube", "twitch", "social-media"):
            with self.subTest(project=project):
                text = (folder / f"{project}.txt").read_text()
                self.assertEqual(text.count(footer), int(project == "youtube"))
                self.assertIn("Make the social posts for this video", text)
                for platform in ("X", "LinkedIn", "Instagram", "Bluesky"):
                    self.assertIn(f"• {platform} ", text)
                self.assertNotRegex(text, r"collection://|notion\.com/|drive\.google\.com/|/Users/")

    def test_portable_files(self):
        with tempfile.TemporaryDirectory() as tmp:
            out = Path(tmp)
            subprocess.run([sys.executable, str(EXPORTER), tmp], check=True, capture_output=True)
            self.assertEqual({p.stem for p in (out / "web").glob("*.zip")}, set(SKILLS))
            for key in SKILLS:
                with self.subTest(skill=key):
                    with zipfile.ZipFile(out / "web" / (key + ".zip")) as web, \
                         zipfile.ZipFile(out / "claude" / (key + ".zip")) as claude:
                        files = {name: web.read(name) for name in web.namelist()}
                        self.assertEqual({key + "/" + k: v for k, v in files.items()},
                                         {name: claude.read(name) for name in claude.namelist()})
                    self.assertIn(f"name: {key}\n", files["SKILL.md"].decode())
                    self.assertIn("assets/icon.png", files)
                    self.assertIn("assets/icon.svg", files)
                    self.assertNotIn("references/creator-profile.md", files)
                    guide = (out / "guides" / (key + ".md")).read_bytes()
                    for text in [guide, *files.values()]:
                        self.assertNotRegex(text, rb"collection://|app\.notion\.com/p/|drive\.google\.com/drive/folders/")
                    for ref in re.findall(rb"\]\(((?:references/)?[\w-]+\.md)\)", files["SKILL.md"]):
                        self.assertIn(ref.decode(), files)
                    if key == "mrdw-youtube-producer":
                        footer = files["references/channel-guide.md"].split(b"## Shared YouTube description footer")[1]
                        self.assertEqual(guide.count(footer.split(b"```text\n")[1].split(b"\n```")[0]), 1)


if __name__ == "__main__":
    unittest.main()
