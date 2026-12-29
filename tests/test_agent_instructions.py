import importlib.util
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
spec = importlib.util.spec_from_file_location('instructions', ROOT / 'scripts/apply-agent-instructions.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class InstructionsTest(unittest.TestCase):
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
            backup, = (home / '.local/state/dotfiles').glob('creator-skills-*')
            self.assertEqual((backup / match.relative_to(home) / 'SKILL.md').read_text(), 'shipped')
            self.assertTrue((backup / link.relative_to(home)).is_symlink())
            self.assertFalse(match.exists() or link.is_symlink())
            self.assertEqual((edited / 'my-notes.md').read_text(), 'custom')
            self.assertTrue((edited.parent / 'handoff').is_symlink())
            self.assertTrue((match.parent / 'handoff/SKILL.md').is_symlink())
            self.assertTrue(rules.read_text().startswith('Keep me.'))
            self.assertEqual(rules.read_text().count(module.CREATOR_START), 1)
            self.assertNotIn('unrelated', rules.read_text())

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
