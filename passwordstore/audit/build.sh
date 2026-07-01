#!/bin/bash
# Build the PasswordStore audit report PDF from Markdown source.
#
# Usage: ./audit/build.sh          (from project root)
#        bash audit/build.sh       (works from anywhere)
#
# Requires (all in the Cyfrin claude devcontainer):
#   - pandoc
#   - xelatex (via texlive-xetex)
#   - eisvogel LaTeX template (at ~/.pandoc/templates/eisvogel.latex)

set -euo pipefail

# Always run from the audit/ directory, regardless of where the script was invoked.
# LaTeX resolves \includegraphics paths (e.g. logo.pdf) relative to the working
# directory, so we need to cd here rather than to the project root.
cd "$(dirname "$0")"

INPUT="report_generator.md"
OUTPUT="20260630_PasswordStore_Audit_Report.pdf"
FILTER="filters/inline-code.lua"

echo "Building $OUTPUT from $INPUT ..."

pandoc "$INPUT" -o "$OUTPUT" \
  --from markdown \
  --template=eisvogel \
  --listings \
  --pdf-engine=xelatex \
  --lua-filter="$FILTER"

echo "Done: $OUTPUT"
