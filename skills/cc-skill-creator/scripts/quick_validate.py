#!/usr/bin/env python3
"""
Quick validation script for skills - minimal version
"""

import re
import sys
from collections.abc import Callable
from pathlib import Path
from typing import Any, cast

import yaml


ALLOWED_PROPERTIES = {"name", "description", "license", "allowed-tools", "metadata"}


def _validate_frontmatter_structure(content: str) -> tuple[dict[str, Any] | None, str | None]:
    """Validate and extract YAML frontmatter from content."""
    if not content.startswith("---"):
        return None, "No YAML frontmatter found"

    match = re.match(r"^---\n(.*?)\n---", content, re.DOTALL)
    if not match:
        return None, "Invalid frontmatter format"

    try:
        frontmatter: Any = yaml.safe_load(match.group(1))
        if not isinstance(frontmatter, dict):
            return None, "Frontmatter must be a YAML dictionary"
        return cast(dict[str, Any], frontmatter), None
    except yaml.YAMLError as e:
        return None, f"Invalid YAML in frontmatter: {e}"


def _validate_frontmatter_keys(frontmatter: dict[str, Any]) -> str | None:
    """Check for unexpected keys in frontmatter."""
    unexpected_keys = set(frontmatter.keys()) - ALLOWED_PROPERTIES
    if unexpected_keys:
        return (
            f"Unexpected key(s) in SKILL.md frontmatter: {', '.join(sorted(unexpected_keys))}. "
            f"Allowed properties are: {', '.join(sorted(ALLOWED_PROPERTIES))}"
        )
    return None


def _validate_name(frontmatter: dict[str, Any]) -> str | None:
    """Validate the name field."""
    if "name" not in frontmatter:
        return "Missing 'name' in frontmatter"

    name: Any = frontmatter.get("name", "")
    if not isinstance(name, str):
        return f"Name must be a string, got {type(name).__name__}"

    name = name.strip()
    if not name:
        return None  # Empty name is allowed at this point

    # Check naming convention (hyphen-case: lowercase with hyphens)
    if not re.match(r"^[a-z0-9-]+$", name):
        return f"Name '{name}' should be hyphen-case (lowercase letters, digits, and hyphens only)"
    if name.startswith("-") or name.endswith("-") or "--" in name:
        return f"Name '{name}' cannot start/end with hyphen or contain consecutive hyphens"
    if len(name) > 64:
        return f"Name is too long ({len(name)} characters). Maximum is 64 characters."

    return None


def _validate_description(frontmatter: dict[str, Any]) -> str | None:
    """Validate the description field."""
    if "description" not in frontmatter:
        return "Missing 'description' in frontmatter"

    description: Any = frontmatter.get("description", "")
    if not isinstance(description, str):
        return f"Description must be a string, got {type(description).__name__}"

    description = description.strip()
    if not description:
        return None  # Empty description is allowed at this point

    if "<" in description or ">" in description:
        return "Description cannot contain angle brackets (< or >)"
    if len(description) > 1024:
        return f"Description is too long ({len(description)} characters). Maximum is 1024 characters."

    return None


def validate_skill(skill_path: str | Path) -> tuple[bool, str]:
    """Basic validation of a skill."""
    skill_path = Path(skill_path)

    # Check SKILL.md exists
    skill_md = skill_path / "SKILL.md"
    if not skill_md.exists():
        return False, "SKILL.md not found"

    # Read and validate frontmatter structure
    content = skill_md.read_text()
    frontmatter, error = _validate_frontmatter_structure(content)
    if error:
        return False, error
    assert frontmatter is not None  # For type checker

    # Run all validators
    validators: list[Callable[[dict[str, Any]], str | None]] = [
        _validate_frontmatter_keys,
        _validate_name,
        _validate_description,
    ]

    for validator in validators:
        error = validator(frontmatter)
        if error:
            return False, error

    return True, "Skill is valid!"


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python quick_validate.py <skill_directory>")
        sys.exit(1)

    valid, message = validate_skill(sys.argv[1])
    print(message)
    sys.exit(0 if valid else 1)
