#!/usr/bin/env python3
"""Refresh managed instructions and archive exact copies of retired skills."""
import argparse
import hashlib
import os
from pathlib import Path
import tempfile

START = '<!-- dotfiles communication start -->'
END = '<!-- dotfiles communication end -->'
CODEX_START = '<!-- dotfiles codex start -->'
CODEX_END = '<!-- dotfiles codex end -->'
CREATOR_START = '<!-- dotfiles creator projects start -->'
CREATOR_END = '<!-- dotfiles creator projects end -->'
ROOT = Path(__file__).resolve().parents[1]
RETIRED = ROOT / 'scripts/retired-skills.tsv'


def managed_block(text, policy, start, end, path):
    if start not in text and end not in text:
        separator = '\n\n' if text.strip() else ''
        return text.rstrip() + separator + start + '\n' + policy.rstrip() + '\n' + end + '\n'
    if text.count(start) != 1 or text.count(end) != 1 or text.index(start) > text.index(end):
        raise ValueError(f'Malformed managed instruction block: {path}')
    before, rest = text.split(start, 1)
    _, after = rest.split(end, 1)
    return before + start + '\n' + policy.rstrip() + '\n' + end + after


def fingerprint(folder):
    """Hash every relative filename and its content. Never follow linked files."""
    digest = hashlib.sha256()
    for path in sorted(folder.rglob('*'), key=lambda file: file.relative_to(folder).as_posix()):
        if path.is_symlink() or not (path.is_dir() or path.is_file()):
            return None
        if path.is_file() and path.name != '.DS_Store':
            digest.update(os.fsencode(path.relative_to(folder)) + b'\0')
            digest.update(hashlib.sha256(path.read_bytes()).digest())
    return digest.hexdigest()


def old_copies(home, *, creators_only=False):
    # Include the full bootstrap's ~/agent mirror. Leave package-manager links alone.
    known = {}
    for row in RETIRED.read_text().splitlines():
        name, guide, hashes = row.split('\t')
        if not name or name in {'.', '..'} or '/' in name or not hashes:
            raise ValueError(f'Invalid retired skill entry: {name}')
        if guide == '-':
            if creators_only:
                continue
        elif not (ROOT / 'docs/creator-projects/guides' / guide).is_file():
            raise ValueError(f'Missing replacement guide for {name}: {guide}')
        known[name] = hashes.split()
    copies = {}
    for client in ('.codex', '.claude', 'agent/codex', 'agent/claude'):
        root = home / client / 'skills'
        if not root.is_dir() or root.resolve() != root:
            continue
        for name, hashes in known.items():
            path = root / name
            if path.is_symlink():
                print(f'Kept linked skill: {path}')
            elif path.is_dir():
                version = fingerprint(path)
                if version in hashes:
                    copies[path] = version
                else:
                    print(f'Kept unrecognized or edited skill: {path}')
    # server-dev.sh created this one shared discovery link to the Claude copy.
    link = home / '.agents/skills/humanizer'
    target = home / '.claude/skills/humanizer'
    if (link.parent.resolve() == link.parent and link.is_symlink()
            and os.readlink(link) == str(target) and target in copies):
        copies[link] = str(target)
    return copies


def archive(home, copies, state, dry_run):
    if not copies:
        return
    if dry_run:
        for path in copies:
            print(f'Would move {path} to a new backup under {state}')
        return
    state.mkdir(parents=True, exist_ok=True)
    backup = Path(tempfile.mkdtemp(prefix='retired-skills-', dir=state))
    print(f'Retired skill backup: {backup}')
    for path, expected in copies.items():
        if path.parent.resolve() != path.parent:
            raise ValueError(f'Redirected skill path: {path}')
        actual = os.readlink(path) if path.is_symlink() else fingerprint(path)
        if actual != expected:
            raise ValueError(f'Skill changed during setup: {path}')
        destination = backup / path.relative_to(home)
        destination.parent.mkdir(parents=True, exist_ok=True)
        path.rename(destination)
        print(f'Archived {path}')


def apply(home, policy, codex_policy, *, creators_only=False, existing_only=False, dry_run=False):
    if not home.is_absolute() or home.resolve() == Path('/') or not home.is_dir():
        raise ValueError('HOME must be an existing absolute directory')
    home = home.resolve()
    index = ROOT / 'docs/creator-projects/README.md'
    if not index.is_file():
        raise ValueError(f'Missing creator guides: {index}')
    location = Path('~') / index.relative_to(home) if home in index.parents else index
    skills = ROOT / 'config/agent/claude/skills'
    if skills.is_dir():
        source = Path('~') / skills.relative_to(home) if home in skills.parents else skills
        codex_policy = codex_policy.replace(
            '## Project instructions and skills\n',
            f'## Project instructions and skills\n\nIf a named skill is missing, check `{source}` '
            'for its SKILL.md before falling back to the project docs. Read only the matching guide.\n')
    pointer = (f'For MrDemonWolf creator work, read `{location}` and only the relevant '
               'Markdown instructions. Prefer these to legacy creator skills. Keep client and employer work separate.')
    codex_path = home / '.codex/AGENTS.md'
    targets = [codex_path, home / '.claude/rules/communication.md']
    updates = []
    for path in targets:
        if (creators_only or existing_only) and not (home / path.relative_to(home).parts[0]).is_dir():
            continue
        for part in [path, *path.parents]:
            if part == home:
                break
            if part.is_symlink():
                raise ValueError(f'Refusing symbolic-link instruction path: {part}')
        if path.exists() and not path.is_file():
            raise ValueError(f'Not an instruction file: {path}')
        original = path.read_text() if path.exists() else ''
        text = original
        if not creators_only:
            # Only Codex needs the final model selection section.
            workflow = codex_policy if path == codex_path else codex_policy.partition('\n## Codex model selection\n')[0]
            text = managed_block(text, workflow, CODEX_START, CODEX_END, path)
            text = managed_block(text, policy, START, END, path)
        text = managed_block(text, pointer, CREATOR_START, CREATOR_END, path)
        updates.append((path, original, text))
    copies = old_copies(home, creators_only=creators_only)
    state = home / '.local/state/dotfiles'
    parents = (home / '.local', state.parent, state)
    if copies and any(p.is_symlink() or (p.exists() and not p.is_dir()) for p in parents):
        raise ValueError(f'Invalid or redirected backup path: {state}')
    for path, original, text in updates:
        if text == original:
            continue
        if dry_run:
            print(f'Would update agent instructions: {path}')
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        if (path.read_text() if path.exists() else '') != original:
            raise ValueError(f'Instructions changed during setup: {path}')
        with tempfile.NamedTemporaryFile(mode='w', dir=path.parent, delete=False) as handle:
            temporary = Path(handle.name)
            handle.write(text)
        try:
            temporary.chmod(path.stat().st_mode & 0o777 if path.exists() else 0o600)
            os.replace(temporary, path)
        finally:
            temporary.unlink(missing_ok=True)
        print(f'Applied agent instructions: {path}')
    archive(home, copies, state, dry_run)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--dry-run', action='store_true')
    scope = parser.add_mutually_exclusive_group()
    scope.add_argument('--existing-only', action='store_true', help='Refresh instructions only for existing agent homes')
    scope.add_argument('--creators-only', action='store_true', help='Only update creator guidance for existing agents')
    args = parser.parse_args()
    source = ROOT / 'config/agent'
    apply(Path(os.environ.get('HOME', '')),
          (source / 'shared/communication.md').read_text(),
          (source / 'codex/AGENTS.md').read_text(),
          creators_only=args.creators_only, existing_only=args.existing_only, dry_run=args.dry_run)
