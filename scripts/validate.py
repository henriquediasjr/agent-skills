#!/usr/bin/env python3
"""Validates skills/*/SKILL.md and agents/*.agent.md against the Agent Skills conventions."""
from __future__ import annotations

import re
import sys
from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parent.parent
NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
LINK_RE = re.compile(r"\]\((?!https?://|#|mailto:)([^)\s]+)\)")
MAX_NAME, MAX_DESCRIPTION = 64, 1024


def frontmatter(path: Path) -> dict:
    text = path.read_text(encoding="utf-8")
    match = re.match(r"^---\n(.*?)\n---\n", text, re.DOTALL)
    if not match:
        raise ValueError("missing YAML frontmatter")
    data = yaml.safe_load(match.group(1))
    if not isinstance(data, dict):
        raise ValueError("frontmatter is not a mapping")
    return data


def check_common(path: Path, data: dict, expected_name: str) -> list[str]:
    errors = []
    name = data.get("name")
    description = data.get("description")
    if name != expected_name:
        errors.append(f"name {name!r} must be {expected_name!r}")
    if not isinstance(name, str) or not NAME_RE.match(name) or len(name) > MAX_NAME:
        errors.append(f"name must be lowercase-hyphenated, <= {MAX_NAME} chars")
    if not isinstance(description, str) or not description.strip():
        errors.append("description is required")
    elif len(description) > MAX_DESCRIPTION:
        errors.append(f"description has {len(description)} chars (max {MAX_DESCRIPTION})")
    for target in LINK_RE.findall(path.read_text(encoding="utf-8")):
        if not (path.parent / target).exists():
            errors.append(f"broken relative link: {target}")
    return errors


def main() -> int:
    failures = 0
    checked = 0
    targets = [(p, p.parent.name) for p in sorted(ROOT.glob("skills/*/SKILL.md"))]
    targets += [(p, p.name.removesuffix(".agent.md")) for p in sorted(ROOT.glob("agents/*.agent.md"))]
    for skill_dir in sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir()):
        if not (skill_dir / "SKILL.md").exists():
            print(f"FAIL skills/{skill_dir.name}: missing SKILL.md")
            failures += 1
    for path, expected in targets:
        checked += 1
        rel = path.relative_to(ROOT)
        try:
            errors = check_common(path, frontmatter(path), expected)
        except (ValueError, yaml.YAMLError) as exc:
            errors = [str(exc)]
        if errors:
            failures += 1
            for error in errors:
                print(f"FAIL {rel}: {error}")
        else:
            print(f"ok   {rel}")
    print(f"\n{checked} files checked, {failures} with errors")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
