"""Check the copy blocks and project sources without accessing any accounts."""

from pathlib import Path
import re
import unittest

ROOT = Path(__file__).resolve().parents[1]
PROJECTS = ROOT / "docs/creator-projects"
GUIDES = PROJECTS / "guides"


class CreatorProjectsTest(unittest.TestCase):
    def test_every_retired_creator_skill_has_a_markdown_replacement(self):
        rows = (ROOT / 'scripts/retired-skills.tsv').read_text().splitlines()
        replacements = set()
        for row in rows:
            name, guide, digests = row.split('\t')
            self.assertRegex(digests, r'^[0-9a-f]{64}( [0-9a-f]{64})*$')
            if guide == '-':
                self.assertEqual(name, 'divi5-skill')
            else:
                replacements.add(guide)
            for client in ('codex', 'claude'):
                self.assertFalse((ROOT / 'config/agent' / client / 'skills' / name).exists(), name)
        self.assertEqual(len(replacements), 9)
        self.assertEqual(replacements, {path.name for path in GUIDES.glob('*.md')})

    def test_paste_blocks(self):
        producer = (GUIDES / 'mrdw-youtube-producer.md').read_text()
        footer = producer.split('### Shared YouTube description footer')[1].split('```text\n')[1].split('\n```')[0]
        self.assertEqual(re.findall(r'https://mrdwolf\.net\S*', footer), [
            'https://mrdwolf.net', 'https://mrdwolf.net/site', 'https://mrdwolf.net/twitch',
            'https://mrdwolf.net/discord', 'https://mrdwolf.net/merch',
        ])
        shortcuts = set()
        app_rules = set()
        reply_rules = set()
        for project in ('youtube', 'twitch', 'social-media'):
            with self.subTest(project=project):
                page = (PROJECTS / f'{project}.md').read_text()
                text, = re.findall(r'^```text\n(.*?)\n```$', page, re.M | re.S)
                rules, = re.findall(r'^Use connected apps for requested changes\..*?(?=\n\n)', text, re.M | re.S)
                app_rules.add(rules)
                reply, = re.findall(r'^In replies to me, .*$', text, re.M)
                self.assertIn('Keep advice separate from copy-ready work', reply)
                reply_rules.add(reply)
                for phrase in ('Notion', 'Google Calendar', 'America/Chicago', 'Google Drive', 'read it back'):
                    self.assertIn(phrase, rules)
                self.assertIn('no guests, including me, and no Meet link', rules)
                self.assertNotRegex(text, r'Never publish, schedule|go live, publish or schedule\.')
                if project == 'twitch':
                    self.assertIn('Twitch calendar', text)
                    self.assertIn('gone from the old slot', text)
                    self.assertIn('Never change OBS or Twitch account settings', text)
                if project == 'youtube':
                    self.assertIn('YouTube calendar', text)
                self.assertEqual(text.count(footer), int(project == 'youtube'))
                self.assertIn('Make the social posts for this video', text)
                self.assertEqual(re.findall(r'^• (\w+)', text, re.M), ['X', 'LinkedIn', 'Instagram', 'Bluesky'])
                shortcuts.add(text.split('When I ask “')[1].split('Never assume access to another project.')[0])
                for filename in re.findall(r'mrdw-[a-z-]+\.md', text):
                    self.assertTrue((GUIDES / filename).is_file(), filename)
        self.assertEqual(len(shortcuts), 1)
        self.assertEqual(len(app_rules), 1)
        self.assertEqual(len(reply_rules), 1)

    def test_public_files(self):
        index = (PROJECTS / 'README.md').read_text()
        guides = list(GUIDES.glob('*.md'))
        for guide in guides:
            self.assertIn(f'(guides/{guide.name})', index)
        for page in PROJECTS.rglob('*.md'):
            with self.subTest(page=page.name):
                text = page.read_text()
                self.assertNotRegex(text, r'collection://|notion\.(com|so)/|drive\.google\.com/|chatgpt\.com/g/|/Users/|creator-profile\.md|cli-ai-conversations')
                for target in re.findall(r'\]\(([^)]+)\)', text):
                    if not target.startswith(('https://', 'http://', '#')):
                        self.assertTrue((page.parent / target.split('#')[0]).exists(), target)


if __name__ == '__main__':
    unittest.main()
