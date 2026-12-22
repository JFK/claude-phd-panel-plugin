#!/usr/bin/env python3
"""Keep the blocks shared by every command identical to their source in shared/.

    python3 scripts/sync_shared.py            rewrite commands/*.md from shared/
    python3 scripts/sync_shared.py --check    exit 1 if any command has drifted

Blocks and where they apply:
  shared/trust-boundary.md   body of '## Trust boundary'   every command
  shared/language.md         body of '## Language'         every command that has the section
  shared/findings-rules.md   'Apply these rules to every finding:' list   every command that has it

shared/language.md contains {{EXAMPLE_HEADING}}. Each command keeps its own value:
the heading it already names in its Language section, e.g. `## Performance Health Summary`.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SHARED = ROOT / "shared"
EXAMPLE = re.compile(r"\(e\.g\., `(## [^`]+)`, table column names\)")


def read(name):
    return (SHARED / name).read_text().strip("\n")


def replace_section(text, heading, body):
    """Replace the body between '## <heading>' and the next '---' rule."""
    start = text.find(f"\n## {heading}\n")
    if start == -1:
        return text, False
    body_start = start + len(f"\n## {heading}\n")
    end = text.find("\n---\n", body_start)
    if end == -1:
        raise ValueError(f"'## {heading}' is not closed by a '---' rule")
    return text[:body_start] + "\n" + body + "\n" + text[end:], True


def replace_rules(text, rules):
    """Replace the findings-rules list: the opening line plus the bullets that follow it."""
    opener = rules.split("\n", 1)[0]
    start = text.find("\n" + opener + "\n")
    if start == -1:
        return text, False
    start += 1
    end = text.find("\n\n", start)
    if end == -1:
        raise ValueError("findings rules are not followed by a blank line")
    return text[:start] + rules + text[end:], True


def render(path):
    text = path.read_text()
    out, _ = replace_section(text, "Trust boundary", read("trust-boundary.md"))
    lang_start = out.find("\n## Language\n")
    if lang_start != -1:
        lang_end = out.find("\n---\n", lang_start)
        m = EXAMPLE.search(out[lang_start:lang_end])
        if not m:
            raise ValueError("Language section names no example heading, e.g. (e.g., `## X Summary`, table column names)")
        out, _ = replace_section(out, "Language", read("language.md").replace("{{EXAMPLE_HEADING}}", m.group(1)))
    out, _ = replace_rules(out, read("findings-rules.md"))
    return text, out


def main():
    check = "--check" in sys.argv[1:]
    drifted = []
    for path in sorted((ROOT / "commands").glob("*.md")):
        try:
            old, new = render(path)
        except ValueError as e:
            print(f"FAIL  {path.name}: {e}")
            drifted.append(path.name)
            continue
        if old != new:
            drifted.append(path.name)
            if check:
                print(f"FAIL  {path.name}: shared block differs from shared/ — run: python3 scripts/sync_shared.py")
            else:
                path.write_text(new)
                print(f"updated {path.name}")
    if check:
        print(f"Shared blocks: {len(drifted)} file(s) out of sync.")
        return 1 if drifted else 0
    if not drifted:
        print("All commands already match shared/.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
