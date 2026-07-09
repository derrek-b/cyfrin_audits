#!/usr/bin/env python3
"""
report_generator_to_md.py

Convert a pandoc/PDF audit source (report_generator.md) into a plain
GitHub-Flavored-Markdown report (report.md).

It strips LaTeX-only scaffolding, converts pandoc-attributed code fences to
plain ```solidity / ```diff, removes `>>` highlight markers, converts the two
`\\begin{center}` tables (risk matrix + issues-found) to Markdown tables,
drops `\\newpage` and raw `{=latex}` blocks, and generates a Markdown Table of
Contents with GitHub-style slug anchors (including the double-hyphen behavior
at em-dashes). Title / author / date / version / "Prepared by" / lead
researcher and the issues-found counts are all derived from the source file, so
this works unchanged for any audit that follows the report_generator template.

Usage (from an audit/ directory):
    python3 report_generator_to_md.py
    python3 report_generator_to_md.py [input.md] [output.md]
"""
import re
import sys

INP = sys.argv[1] if len(sys.argv) > 1 else 'report_generator.md'
OUT = sys.argv[2] if len(sys.argv) > 2 else 'report.md'

# GitHub heading-slug algorithm: lowercase, drop backticks, remove anything that
# isn't a word char / space / hyphen, then replace each space with a hyphen
# (spaces are NOT collapsed -- e.g. " — " becomes "--").
def slug(text):
    s = re.sub(r'\s*\{#[^}]*\}\s*$', '', text.strip())
    s = s.lower().replace('`', '')
    s = re.sub(r'[^\w\s-]', '', s)
    return s.strip().replace(' ', '-')

raw = open(INP).read()

# --- pull metadata from the YAML frontmatter + title page ---
fm = re.match(r'^---\n(.*?)\n---\n', raw, flags=re.DOTALL)
front = fm.group(1) if fm else ''
def meta(key, default=''):
    m = re.search(rf'^{key}:\s*(.+)$', front, flags=re.M)
    return m.group(1).strip() if m else default
title  = meta('title', 'Audit Report')
author = meta('author', '')
date   = meta('date', '')
vm = re.search(r'Version\s+([0-9][0-9.]*)', raw)
version = f'Version {vm.group(1)}' if vm else 'Version 1.0'

# "Prepared by:" line and "Lead Security Researcher:" (name may be on next line)
body_all = raw.split('\n')
prepared_by = next((l.strip() for l in body_all if l.strip().startswith('Prepared by:')), '')
lead = ''
for i, l in enumerate(body_all):
    if l.strip().startswith('Lead Security Researcher:'):
        after = l.split(':', 1)[1].strip()
        if not after:
            after = next((x.strip() for x in body_all[i+1:] if x.strip()), '')
        lead = 'Lead Security Researcher: ' + after
        break

# --- isolate the body (everything from the first top-level '# ' heading) ---
raw = re.sub(r'^---\n.*?\n---\n', '', raw, count=1, flags=re.DOTALL)
lines = raw.split('\n')
start = next((i for i, l in enumerate(lines) if re.match(r'^#\s+\S', l)
              and 'Table of Contents' not in l), 0)
# skip the auto title-page heading if pandoc used one identical to title
body_lines = lines[start:]

# map pandoc appendix anchors -> GitHub slugs
appendix_anchor = {}
for l in body_lines:
    m = re.match(r'^#{1,3}\s+(.*?)\s*\{#([^}]+)\}\s*$', l)
    if m:
        appendix_anchor['#' + m.group(2)] = '#' + slug(m.group(1))

RISK = """|            |        | Impact |        |     |
| ---------- | ------ | ------ | ------ | --- |
|            |        | High   | Medium | Low |
|            | High   | H      | H/M    | M   |
| Likelihood | Medium | H/M    | M      | M/L |
|            | Low    | M      | M/L    | L   |"""

# issues-found counts, derived from the finding headers (### [X-n])
sev = {'H': 0, 'M': 0, 'L': 0, 'G': 0, 'I': 0}
for l in body_lines:
    m = re.match(r'^###\s+\[([HMLGI])-\d+\]', l)
    if m:
        sev[m.group(1)] += 1
total = sum(sev.values())
ISSUES = ('| Severity | Number of findings |\n'
          '| -------- | :----------------: |\n'
          f'| High     | {sev["H"]}                  |\n'
          f'| Medium   | {sev["M"]}                  |\n'
          f'| Low      | {sev["L"]}                  |\n'
          f'| Gas      | {sev["G"]}                  |\n'
          f'| Info     | {sev["I"]}                  |\n'
          f'| TOTAL    | {total}                 |')

out, headers = [], []
in_code = False
code_kind = None
skip_center = False
center_seen = 0

for l in body_lines:
    if in_code:
        if re.match(r'^\s*```\s*$', l):
            if code_kind != 'latexskip':
                out.append(l)
            in_code, code_kind = False, None
            continue
        if code_kind == 'latexskip':
            continue
        out.append(re.sub(r'^>>', '  ', l))
        continue

    m = re.match(r'^(\s*)```(.*)$', l)
    if m:
        indent, attr = m.group(1), m.group(2).strip()
        if attr.startswith('{'):
            if '=latex' in attr:
                in_code, code_kind = True, 'latexskip'
            elif 'solidity' in attr:
                in_code, code_kind = True, 'solidity'; out.append(indent + '```solidity')
            elif 'diff' in attr:
                in_code, code_kind = True, 'diff'; out.append(indent + '```diff')
            else:
                in_code, code_kind = True, 'plain'; out.append(indent + '```')
        else:
            in_code, code_kind = True, 'plain'; out.append(indent + '```')
        continue

    if skip_center:
        if l.strip().startswith(r'\end{center}'):
            skip_center = False
        continue
    if l.strip().startswith(r'\begin{center}'):
        skip_center = True; center_seen += 1
        out.append(RISK if center_seen == 1 else ISSUES)
        continue
    if l.strip() == r'\newpage':
        continue

    l = re.sub(r'\s*\{#[^}]*\}\s*$', '', l)                      # strip header anchors
    for old, new in sorted(appendix_anchor.items(), key=lambda kv: -len(kv[0])):
        l = l.replace(old, new)                                  # fix cross-refs (longest first)
    if re.match(r'^[0-9a-f]{40}$', l.strip()):                   # wrap commit hash
        l = '`' + l.strip() + '`'

    hm = re.match(r'^(#{1,3})\s+(.*)$', l)
    if hm:
        headers.append((len(hm.group(1)), hm.group(2).strip()))
    out.append(l)

# --- table of contents ---
def esc(t):
    return t.replace('[', r'\[').replace(']', r'\]')
toc = ['# Table of Contents', '',
       f'- [{title}](#{slug(title)})',
       '- [Table of Contents](#table-of-contents)']
for lvl, text in headers:
    toc.append('  ' * (lvl - 1) + f'- [{esc(text)}](#{slug(text)})')

head = [f'# {title}', '']
if version: head.append(f'**{version}**')
if author:  head.append(f'**{author}**')
if date:    head.append(f'_{date}_')
head.append('')
if prepared_by: head.append(prepared_by)
if lead:        head.append(lead)
head += ['', '---', '']

doc = '\n'.join(head + toc + [''] + out)
doc = re.sub(r'\n{3,}', '\n\n', doc).rstrip() + '\n'
open(OUT, 'w').write(doc)
print(f'wrote {OUT} ({doc.count(chr(10)) + 1} lines); '
      f'findings H{sev["H"]} M{sev["M"]} L{sev["L"]} G{sev["G"]} I{sev["I"]} = {total}')
