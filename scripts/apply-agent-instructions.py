#!/usr/bin/env python3
"""Apply portable agent instructions without replacing personal notes."""
import os
from pathlib import Path
import tempfile

START = '<!-- dotfiles communication start -->'
END = '<!-- dotfiles communication end -->'
CODEX_START = '<!-- dotfiles codex start -->'
CODEX_END = '<!-- dotfiles codex end -->'


def managed_block(text, policy, start, end, path):
    if start not in text and end not in text:
        separator = '\n\n' if text.strip() else ''
        return text.rstrip() + separator + start + '\n' + policy.rstrip() + '\n' + end + '\n'
    if text.count(start) != 1 or text.count(end) != 1 or text.index(start) > text.index(end):
        raise ValueError(f'Malformed managed instruction block: {path}')
    before, rest = text.split(start, 1)
    _, after = rest.split(end, 1)
    return before + start + '\n' + policy.rstrip() + '\n' + end + after


def apply(home, policy, codex_policy):
    if not home.is_absolute() or home == Path('/') or not home.is_dir():
        raise ValueError('HOME must be an existing absolute directory')
    codex_path = home / '.codex/AGENTS.md'
    targets = [codex_path, home / '.claude/rules/communication.md']
    updates = []
    for path in targets:
        for part in [path, *path.parents]:
            if part == home:
                break
            if part.is_symlink():
                raise ValueError(f'Refusing symbolic-link instruction path: {part}')
        if path.exists() and not path.is_file():
            raise ValueError(f'Not an instruction file: {path}')
        original = path.read_text() if path.exists() else ''
        text = original
        if path == codex_path:
            text = managed_block(text, codex_policy, CODEX_START, CODEX_END, path)
        text = managed_block(text, policy, START, END, path)
        updates.append((path, original, text))
    for path, original, text in updates:
        if text == original:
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


if __name__ == '__main__':
    source = Path(__file__).resolve().parents[1] / 'config/agent'
    apply(Path(os.environ.get('HOME', '')),
          (source / 'shared/communication.md').read_text(),
          (source / 'codex/AGENTS.md').read_text())
