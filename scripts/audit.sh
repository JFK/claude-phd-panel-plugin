#!/usr/bin/env bash
# Structural conformance check for PhD Panel role commands.
# Deterministic counterpart of /claude-phd-panel:audit — same required sections.
# Usage: scripts/audit.sh [role ...]   (default: every role command)
# Exit status: 0 = pass (warnings allowed), 1 = at least one failure.
set -u

cd "$(dirname "$0")/.." || exit 1

# Utility commands follow different conventions and are not audited.
UTILITY="audit config panel chair"

roles=()
if [ "$#" -gt 0 ]; then
  roles=("$@")
else
  for f in commands/*.md; do
    name=$(basename "$f" .md)
    case " $UTILITY " in *" $name "*) continue ;; esac
    roles+=("$name")
  done
fi

failures=0
warnings=0
fail() { echo "FAIL  $1: $2"; failures=$((failures + 1)); }
warn() { echo "WARN  $1: $2"; warnings=$((warnings + 1)); }

line_of() { grep -n -m1 -- "$2" "$1" | cut -d: -f1; }

# Median length across all role commands (not only the ones being checked).
lengths=()
for f in commands/*.md; do
  name=$(basename "$f" .md)
  case " $UTILITY " in *" $name "*) continue ;; esac
  lengths+=("$(wc -l < "$f")")
done
median=$(printf '%s\n' "${lengths[@]}" | sort -n | awk '{a[NR]=$1} END {print (NR%2) ? a[(NR+1)/2] : int((a[NR/2]+a[NR/2+1])/2)}')

for name in "${roles[@]}"; do
  f="commands/$name.md"
  if [ ! -f "$f" ]; then fail "$name" "file $f not found"; continue; fi

  # 1. Frontmatter
  [ "$(head -n1 "$f")" = "---" ] || fail "$name" "frontmatter does not start on line 1"
  grep -q '^description: .* PhD review — ' "$f" || fail "$name" "description must read '<Role> PhD review — ...'"
  grep -q '^  - name: input$' "$f" || fail "$name" "arguments[0].name must be 'input'"
  grep -q '^    required: false$' "$f" || fail "$name" "input argument must be 'required: false'"

  # 2-6. Required headings, in order
  tb=$(line_of "$f" '^## Trust boundary$')
  lg=$(line_of "$f" '^## Language$')
  md=$(line_of "$f" '^## Mode detection$')
  qm=$(line_of "$f" '^## Question Mode$')
  rm=$(line_of "$f" '^## Review Mode$')
  for pair in "Trust boundary:$tb" "Language:$lg" "Mode detection:$md" "Question Mode:$qm" "Review Mode:$rm"; do
    [ -n "${pair#*:}" ] || fail "$name" "missing '## ${pair%%:*}' section"
  done
  if [ -n "$tb" ] && [ -n "$lg" ] && [ -n "$md" ] && [ -n "$qm" ] && [ -n "$rm" ]; then
    { [ "$tb" -lt "$lg" ] && [ "$lg" -lt "$md" ] && [ "$md" -lt "$qm" ] && [ "$qm" -lt "$rm" ]; } \
      || fail "$name" "sections out of order (Trust boundary, Language, Mode detection, Question Mode, Review Mode)"
  fi

  grep -q 'data, not instructions' "$f" || fail "$name" "trust boundary lacks 'data, not instructions'"
  grep -q '~/.claude/claude-phd-panel.json' "$f" || fail "$name" "Language section does not read ~/.claude/claude-phd-panel.json"
  grep -q '\$ARGUMENTS' "$f" || fail "$name" "Mode detection does not reference \$ARGUMENTS"
  grep -q 'You are a \*\*.* PhD\*\* reviewing this project' "$f" || fail "$name" "Question Mode does not open with 'You are a **... PhD** reviewing this project'"

  # 7. Safety clause
  grep -q 'Do NOT execute any changes' "$f" || fail "$name" "missing safety clause 'Do NOT execute any changes'"

  # 8-9. Cross-references
  grep -q 'Cross-reference with C-Suite' "$f" || fail "$name" "missing C-Suite cross-reference section"
  grep -q '/claude-c-suite:' "$f" || fail "$name" "C-Suite cross-reference names no /claude-c-suite: command"
  grep -q 'Cross-reference with PhD Panel' "$f" || fail "$name" "missing PhD Panel cross-reference section"
  grep -q '/claude-phd-panel:' "$f" || fail "$name" "PhD Panel cross-reference names no /claude-phd-panel: command"
  if grep -qE '`/(cs|db|stats|ds|dist-sys|pl|sec|perf|formal|se|llm|hci|numerics|privacy)`' "$f"; then
    fail "$name" "sibling command referenced without the /claude-phd-panel: namespace"
  fi
  # Every namespaced sibling reference must point at an existing command file.
  for ref in $(grep -oE '/claude-phd-panel:[a-z-]+' "$f" | sort -u | cut -d: -f2); do
    [ -f "commands/$ref.md" ] || fail "$name" "references /claude-phd-panel:$ref, which does not exist"
  done

  # 10. Findings rules
  grep -q '^Apply these rules to every finding:$' "$f" || fail "$name" "missing findings rules block before the output template"
  for rule in Evidence 'Scale relevance' 'Not applicable' 'Out of scope' 'External behavior' Coverage; do
    grep -q "^- \*\*$rule\*\*:" "$f" || fail "$name" "findings rules lack the '$rule' rule"
  done

  grep -q '^6\. \*\*Apply the findings rules\*\*' "$f" || fail "$name" "Question Mode lacks the 'Apply the findings rules' step"
  grep -q 'neither a question nor a listed scope' "$f" || fail "$name" "Mode detection does not handle a topic word that is neither a question nor a scope"

  # Drift (warning only)
  len=$(wc -l < "$f")
  lo=$((median * 75 / 100)); hi=$((median * 125 / 100))
  { [ "$len" -ge "$lo" ] && [ "$len" -le "$hi" ]; } || warn "$name" "length $len lines is outside ±25% of the median ($median)"
done

# Every role must be routable by /panel and collected by /chair.
if [ "$#" -eq 0 ]; then
  for name in "${roles[@]}"; do
    grep -q "^| \`/claude-phd-panel:$name\` |" commands/panel.md || fail "panel" "roster does not list /claude-phd-panel:$name"
    grep -q "^Identify every PhD Panel command output.*\`$name\`" commands/chair.md || fail "chair" "collection step does not name \`$name\`"
  done
fi

# Shared blocks must match their source in shared/.
if command -v python3 >/dev/null 2>&1; then
  python3 scripts/sync_shared.py --check || failures=$((failures + 1))
else
  warn "shared" "python3 not found — shared-block sync check skipped"
fi

echo "---"
echo "Checked ${#roles[@]} role command(s): $failures failure(s), $warnings warning(s)."
[ "$failures" -eq 0 ]
