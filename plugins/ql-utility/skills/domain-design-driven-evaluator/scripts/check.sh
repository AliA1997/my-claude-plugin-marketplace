#!/usr/bin/env bash
# Verify the domain-driven-design evaluator's artifacts.
#   1. Required files exist.
#   2. DECISIONS.md stays under 20 entries.
#   3. Local links in references/index.md resolve.
#   4. SVG diagrams are well-formed XML.
#   5. Project files cited in the domain docs still exist (drift check).
#   6. Every case and absent line in evals/domain-evals.md holds.
# Usage: scripts/check.sh   (run from the project root, or set PROJECT_ROOT; PROJECT names the references/ folder)
# Exit 0 when everything passes, 1 otherwise.

set -u

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="${PROJECT:-QamarFlow}"
DEFAULT_ROOT="$(pwd)"
PROJECT_ROOT="${PROJECT_ROOT:-$DEFAULT_ROOT}"
DOMAIN_DOC="references/$PROJECT/domain-model.md"
fail=0

ok()  { echo "PASS  $*"; }
bad() { echo "FAIL  $*"; fail=1; }

# Pick a working Python for the XML check. On Windows, python3 is often a stub that fails.
PY=""
for candidate in python3 python; do
  if "$candidate" -c "" >/dev/null 2>&1; then PY="$candidate"; break; fi
done

# 1. Required files
for f in \
  SKILL.md DECISIONS.md state.md \
  references/index.md references/ddd-concepts.md \
  "$DOMAIN_DOC" references/$PROJECT/suggested-design.md \
  references/$PROJECT/bounded-context-relationships.svg \
  references/$PROJECT/domain-change-impact.svg \
  evals/domain-evals.md; do
  if [ -f "$SKILL_DIR/$f" ]; then ok "exists $f"; else bad "missing $f"; fi
done

# 2. DECISIONS.md under 20 entries
entries=$(grep -c '^- ' "$SKILL_DIR/DECISIONS.md" 2>/dev/null)
entries=${entries:-0}
if [ "$entries" -lt 20 ]; then
  ok "DECISIONS.md has $entries entries (limit 20)"
else
  bad "DECISIONS.md has $entries entries (limit 20): promote or prune"
fi

# 3. Local links in index.md resolve (skip http and https links)
while IFS= read -r link; do
  if [ -e "$SKILL_DIR/references/$link" ]; then
    ok "index link $link"
  else
    bad "index link broken: $link"
  fi
done < <(grep -oE '\]\([^)]+\)' "$SKILL_DIR/references/index.md" | sed -E 's/^\]\((.*)\)$/\1/' | grep -vE '^https?://')

# 4. SVG diagrams are well-formed XML
if [ -z "$PY" ]; then
  bad "no python found, cannot check SVG well-formedness"
else
  for svg in "$SKILL_DIR"/references/*/*.svg; do
    [ -f "$svg" ] || continue
    if "$PY" -c "import sys, xml.etree.ElementTree as ET; ET.parse(sys.argv[1])" "$svg" 2>/dev/null; then
      ok "well-formed $(basename "$svg")"
    else
      bad "not well-formed XML: $svg"
    fi
  done
fi

# 5. Project files cited in backticks in the domain doc exist (drift check)
while IFS= read -r p; do
  if [ -e "$PROJECT_ROOT/$p" ]; then
    ok "project file $p"
  else
    bad "project file not found: $p (update the doc or PROJECT_ROOT)"
  fi
done < <(grep -ohE '`[^`]+\.(ts|tsx|js|md|yml)`' "$SKILL_DIR/$DOMAIN_DOC" | tr -d '`' | sort -u)

# 6. Eval cases: "- case:" must contain the literal, "- absent:" must not
while IFS= read -r line; do
  case "$line" in
    "- case: "*)   kind=must;   body="${line#- case: }" ;;
    "- absent: "*) kind=absent; body="${line#- absent: }" ;;
    *) continue ;;
  esac
  id=$(printf '%s' "$body"   | awk -F' => ' '{print $1}')
  file=$(printf '%s' "$body" | awk -F' => ' '{print $2}')
  text=$(printf '%s' "$body" | awk -F' => ' '{print $3}')
  target="$SKILL_DIR/$file"
  if [ ! -f "$target" ]; then
    bad "eval $id: file not found: $file"
  elif [ "$kind" = must ]; then
    if grep -qF -- "$text" "$target"; then ok "eval $id"; else bad "eval $id: '$text' not in $file"; fi
  else
    if grep -qF -- "$text" "$target"; then bad "eval $id: '$text' should not be in $file"; else ok "eval $id"; fi
  fi
done < "$SKILL_DIR/evals/domain-evals.md"

echo
if [ "$fail" -eq 0 ]; then
  echo "ALL CHECKS PASSED"
else
  echo "CHECKS FAILED"
fi
exit "$fail"
