import importlib.util
from pathlib import Path
import re
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('instructions', ROOT / 'scripts/apply-agent-instructions.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class InstructionsTest(unittest.TestCase):
    def test_existing_clients_can_use_project_skills_without_an_installer(self):
        agent = ROOT / 'config/agent'
        skills = agent / 'claude/skills'
        policy = (agent / 'codex/AGENTS.md').read_text()
        shared = dict(line.split('\t') for line in (agent / 'shared-skills.tsv').read_text().splitlines())
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp).resolve()
            for folder in ('.codex', '.claude'):
                (home / folder).mkdir()
            module.apply(home, 'style', policy, existing_only=True)
            for path in (home / '.codex/AGENTS.md', home / '.claude/rules/communication.md'):
                text = path.read_text()
                self.assertIn(str(skills), text)
                self.assertNotIn('divi5-skill', text)
                self.assertIn('node_modules/next/dist/docs/', text)
                for folder in ('dark-mode-design', 'rust-development', 'swift-concurrency',
                               'vercel-react-best-practices', 'react-native-skills', 'react-doctor'):
                    guide = (skills / shared[folder] / 'SKILL.md').read_text()
                    name = re.search(r'^name: (.+)$', guide, re.M).group(1)
                    self.assertIn(f'`{name}`', text)
                self.assertFalse((home / '.agents').exists())

    def test_web_rules_resolve_and_both_swiftui_packs_match(self):
        agent = ROOT / 'config/agent'
        web = agent / 'claude/skills/vercel-react-best-practices'
        rules = set(re.findall(r'^- `([a-z0-9-]+)` - ', (web / 'SKILL.md').read_text(), re.M))
        self.assertTrue(rules)
        self.assertEqual(rules, {p.stem for p in (web / 'rules').glob('*.md')})
        apple = agent / 'claude/skills/swiftui-expert-skill'
        self.assertTrue((apple / 'SKILL.md').is_file())
        self.assertEqual(module.fingerprint(apple), module.fingerprint(agent / 'codex/skills/swiftui-expert-skill'))

    def test_optional_swift_reviewer_stays_explicit(self):
        agent = ROOT / 'config/agent'
        reviewer = Path('skills/swift-concurrency-pro')
        for name in ('SKILL.md', 'agents/openai.yaml'):
            self.assertEqual((agent / 'codex' / reviewer / name).read_text(),
                             (agent / 'claude' / reviewer / name).read_text())
        policy = (agent / 'codex' / reviewer / 'agents/openai.yaml').read_text()
        self.assertIn('allow_implicit_invocation: false', policy)

    def test_preserves_personal_rules_and_updates_without_duplicates(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            (home / '.codex').mkdir()
            path = home / '.codex/AGENTS.md'
            path.write_text('Personal instructions stay.\n')
            for policy in ['old policy', 'new policy', 'new policy']:
                module.apply(home, policy, 'Shared workflow\n## Codex model selection\nCodex workflow')
            self.assertFalse((home / 'AGENTS.md').exists())
            self.assertEqual(path.read_text().count(module.CODEX_START), 1)
            self.assertIn('Codex workflow', path.read_text())
            self.assertTrue(path.read_text().startswith('Personal instructions stay.'))
            for relative in ['.codex/AGENTS.md', '.claude/rules/communication.md']:
                text = (home / relative).read_text()
                self.assertEqual(text.count(module.START), 1)
                self.assertEqual(text.count('Shared workflow'), 1)
                self.assertEqual(text.count(module.CREATOR_START), 1)
                self.assertIn('docs/creator-projects/README.md', text)
                self.assertIn('new policy', text)
                self.assertNotIn('old policy', text)
            self.assertNotIn('Codex workflow', (home / '.claude/rules/communication.md').read_text())

    def test_leaves_existing_home_instructions_untouched(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp)
            standalone = home / 'AGENTS.md'
            standalone.write_text('Another tool uses this file.\n')
            module.apply(home, 'policy', 'Codex workflow')
            self.assertEqual(standalone.read_text(), 'Another tool uses this file.\n')

    def test_refuses_symlinks_and_malformed_blocks_before_any_write(self):
        for unsafe in ['symlink', 'malformed']:
            with self.subTest(unsafe=unsafe), tempfile.TemporaryDirectory() as tmp:
                home = Path(tmp)
                (home / '.codex').mkdir()
                path = home / '.codex/AGENTS.md'
                if unsafe == 'symlink':
                    path.symlink_to(home / 'outside')
                else:
                    path.write_text(module.START)
                with self.assertRaises(ValueError):
                    module.apply(home, 'policy', 'Codex workflow')
                self.assertFalse((home / '.claude').exists())

    def test_creator_migration_preserves_edits_links_and_unrelated_notes(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp).resolve()
            edited = home / '.codex/skills/humanizer'
            match = home / '.claude/skills/humanizer'
            for folder in (edited, match):
                folder.mkdir(parents=True)
                (folder / 'SKILL.md').write_text('shipped')
            (edited / 'my-notes.md').write_text('custom')
            (edited.parent / 'handoff').symlink_to(edited)
            (match.parent / 'handoff').mkdir()
            (match.parent / 'handoff/SKILL.md').symlink_to(match / 'SKILL.md')
            link = home / '.agents/skills/humanizer'
            link.parent.mkdir(parents=True)
            link.symlink_to(match)
            rules = home / '.codex/AGENTS.md'
            rules.write_text('Keep me.\n')
            registry = home / 'retired.tsv'
            digest = module.fingerprint(match)
            registry.write_text(f'humanizer\tmrdw-humanizer.md\t{digest}\nhandoff\tmrdw-handoff.md\t{digest}\n')
            with patch.object(module, 'RETIRED', registry):
                for _ in range(2):
                    module.apply(home, 'unrelated', 'unrelated', creators_only=True)
            backup, = (home / '.local/state/dotfiles').glob('retired-skills-*')
            self.assertEqual((backup / match.relative_to(home) / 'SKILL.md').read_text(), 'shipped')
            self.assertTrue((backup / link.relative_to(home)).is_symlink())
            self.assertFalse(match.exists() or link.is_symlink())
            self.assertEqual((edited / 'my-notes.md').read_text(), 'custom')
            self.assertTrue((edited.parent / 'handoff').is_symlink())
            self.assertTrue((match.parent / 'handoff/SKILL.md').is_symlink())
            self.assertTrue(rules.read_text().startswith('Keep me.'))
            self.assertEqual(rules.read_text().count(module.CREATOR_START), 1)
            self.assertNotIn('unrelated', rules.read_text())

    def test_only_full_migration_archives_known_retired_tools(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp).resolve()
            old = home / '.codex/skills/divi5-skill'
            edited = home / '.claude/skills/divi5-skill'
            for path in (old, edited):
                path.mkdir(parents=True)
                (path / 'SKILL.md').write_text('original')
            (edited / 'notes').write_text('personal')
            registry = home / 'retired.tsv'
            registry.write_text(f'divi5-skill\t-\t{module.fingerprint(old)}\n')
            with patch.object(module, 'RETIRED', registry):
                module.apply(home, '', '', creators_only=True)
                module.apply(home, '', '', existing_only=True, dry_run=True)
                self.assertTrue(old.exists())
                for _ in range(2):
                    module.apply(home, 'style', 'workflow', existing_only=True)
            backup, = (home / '.local/state/dotfiles').glob('retired-skills-*')
            self.assertEqual((backup / old.relative_to(home) / 'SKILL.md').read_text(), 'original')
            self.assertFalse(old.exists())
            self.assertEqual((edited / 'notes').read_text(), 'personal')

    def test_redirected_backup_refused_before_writing(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = Path(tmp).resolve()
            (home / '.local').symlink_to(home)
            with patch.object(module, 'old_copies', return_value={home / 'skill': 'known'}):
                with self.assertRaisesRegex(ValueError, 'backup path'):
                    module.apply(home, 'policy', 'Codex workflow')
            self.assertFalse((home / '.codex').exists())


if __name__ == '__main__':
    unittest.main()
