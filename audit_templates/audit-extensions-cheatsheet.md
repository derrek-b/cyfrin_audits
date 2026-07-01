# Audit Extensions Cheatsheet

Quick reference for the VSCode extensions actively used during Solidity audit work in the Cyfrin `web3-dev-containers/claude` stack.

> **Keyboard shortcut note:** Some extension docs list `Cmd` (macOS). On Windows/Linux/WSL2, substitute `Ctrl` unless noted. VSCode's keybinding editor (`Ctrl+K Ctrl+S`) shows the actual platform binding and lets you rebind anything.

---

## Quick Reference

### Inline Bookmark tags (our custom config)

Drop these as `// @tag content` comments. Each gets a colored gutter marker + sidebar entry. Trailing whitespace is required.

| Tag | Color | Use for |
|---|---|---|
| `@audit` | gold `#FFC800` | First-pass "look at this later" |
| `@audit-issue` | red `#FF3232` | Confirmed issue, ready to write up |
| `@audit-info` | blue `#64B4FF` | Context note, not a finding |
| `@audit-ok` | green `#50DC50` | Verified safe — what you've cleared |
| `@todo` (or `TODO:`) | orange `#FF8C00` | Your own to-do |
| `@remind` | magenta `#E91E63` | Process reminder |
| `@follow-up` | teal `#26C6DA` | Defer-and-return |
| `@note` | gray-blue `#8898AA` | General observation |
| `// ! text` | red `#FF2D00` | Alert (also styled by Better Comments) |
| `// ? text` | blue `#3498DB` | Question (also styled by Better Comments) |
| `// * text` | green `#98C379` | Highlight (also styled by Better Comments) |

### Top commands across all extensions

| Action | Command / Shortcut | Extension |
|---|---|---|
| Add selected code → finding | `Ctrl/Cmd + 3` | weAudit |
| Add selected code → note | `Ctrl/Cmd + 4` | weAudit |
| Delete finding under cursor | `Ctrl/Cmd + 5` | weAudit |
| Edit finding under cursor | `Ctrl/Cmd + 6` | weAudit |
| Mark current file as reviewed | `Ctrl/Cmd + 7` | weAudit |
| Mark region as reviewed | `Ctrl/Cmd + Shift + 7` | weAudit |
| Jump next/prev inline bookmark | Command Palette: `Inline Bookmarks: Jump to Next/Previous` | Inline Bookmarks |
| Filter bookmarks sidebar | Command Palette: `inlineBookmarks.setTreeViewFilterWords` | Inline Bookmarks |
| Toggle inline git blame | Command Palette: `GitLens: Toggle Line Blame` | GitLens |
| Open file history | Command Palette: `GitLens: Toggle File History` | GitLens |
| Solidity Metrics report | Command Palette: `Solidity Metrics: Export current metrics report` | Solidity Metrics |
| Flatten current contract | Command Palette: `Solidity Flattener - flatten current file` | Solidity Flattener |
| Open Graphviz `.dot` preview | Command Palette: `> graphviz preview` | Graphviz Interactive Preview |
| Toggle markdown preview | `Ctrl + Shift + V` (MAIO) or `Ctrl + Shift + M` (MPE) | Markdown tools |
| MAIO format toggles | `Ctrl + B` (bold), `Ctrl + I` (italic), `Alt + S` (strikethrough) | Markdown All in One |
| Insert/update TOC | Command Palette: `Markdown All in One: Create/Update Table of Contents` | Markdown All in One |
| Export findings → markdown | Command Palette: `weAudit: Export Findings as Markdown` | weAudit |

### Suggested first-touch workflow on a new audit target

```text
1. Open .github/workflows/ → read CI YAML (what tests run automatically)
2. Run: slither . --print contract-summary (from terminal)
3. Solidity Metrics: Export current metrics report → read HTML output
4. Open main contract → read top-to-bottom with Solidity Visual Developer hovers active
5. Drop @audit Inline Bookmarks as you read
6. Promote confirmed findings to weAudit (Cmd+3) with severity in description
7. Mark files reviewed (Cmd+7) as you finish each one
8. Final pass: open Inline Bookmarks sidebar + weAudit sidebar → walk every entry
9. weAudit: Export Findings as Markdown → drop into your audit report
```

---

## Per-Extension Reference

### Solidity Visual Developer

- **ID:** `tintinweb.solidity-visual-auditor`
- **Purpose:** Security-focused syntax/semantic highlighting, contract outline, hover info, call graphs, UML generation, audit annotation support. The most security-aware Solidity LSP-adjacent extension.
- **Auto-installs (via `extensionPack`):** `tintinweb.vscode-solidity-flattener`, `tintinweb.vscode-inline-bookmarks`, `jebbs.plantuml`, `tintinweb.vscode-ethover`, plus dependencies `tintinweb.vscode-solidity-language` and `tintinweb.graphviz-interactive-preview`.

**User-invoked features (discover via Command Palette → type "Solidity"):**

- Suggest top-level (entrypoint) contracts
- Flatten current or all suggested top-level contracts
- List all function signatures (human-readable or JSON)
- Open contract in Remix via external browser
- Generate report/graphs for selected files/folders
- Generate UML diagrams from code
- Search for contracts likely to be deployed
- Account address actions (Etherscan lookup, code view, bytecode decompile)

**Key configuration keys** (in `settings.json` or devcontainer `customizations.vscode.settings`):

- `solidity-va.mode.active` — master enable/disable
- `Solidity-va.parser.parseImports` — recursive import parsing
- `Solidity-va.outline.decorations` — decorate functions by mutability/visibility
- `Solidity-va.outline.extras` — complexity + state-variable access annotations
- `solidity-va.preview.dot` — render dot output via Graphviz
- `Solidity-va.codelens.enable` — inline code actions

**Full docs:** [github.com/tintinweb/vscode-solidity-auditor](https://github.com/tintinweb/vscode-solidity-auditor)

---

### Solidity Metrics

- **ID:** `tintinweb.solidity-metrics`
- **Purpose:** Generates an HTML metrics report for a contract or folder — LOC, cyclomatic complexity, inheritance depth, function counts, external call surface, SWC weakness references. Run once per audit target to size scope and find complexity hotspots.

**Commands:**

| Command | How |
|---|---|
| `Solidity Metrics: Export current metrics report` | Command Palette (`Ctrl+Shift+P`) |
| Same export | Right-click the editor title area |
| Scope-file analysis | Pass `scopefile.txt` listing files to analyze |

**Backed by:** [ConsenSys' Sūrya](https://github.com/ConsenSys/surya) for AST analysis + Chart.js for visualizations.

**Typical workflow:** Right-click a folder containing contracts in the file tree → run metrics → read the report. The "table of contents" for your audit.

**Full docs:** [github.com/ConsenSys/vscode-solidity-metrics](https://github.com/ConsenSys/vscode-solidity-metrics)

---

### Solidity Flattener

- **ID:** `tintinweb.vscode-solidity-flattener`
- **Purpose:** Flattens a contract and its imports into a single `.sol` file. Useful for comparing against Etherscan's flattened verified source (a mismatch = the deployment doesn't match the repo — major finding) and for feeding contracts to tools that struggle with imports.

**Commands:**

| Command | How |
|---|---|
| `Solidity: flatten selected file(s)` | Right-click a `.sol` file or selection |
| `Solidity Flattener - flatten current file` | Command Palette |
| `vscode-solidity-flattener.flatten` | Programmatic (for other extensions) |

**Note:** Older versions required `truffle` installed. With Foundry-based projects you may need `forge flatten` from CLI instead — the extension's flattener was written for Truffle's import resolver.

**Full docs:** [github.com/tintinweb/vscode-solidity-flattener](https://github.com/tintinweb/vscode-solidity-flattener)

---

### Inline Bookmarks

- **ID:** `tintinweb.vscode-inline-bookmarks`
- **Purpose:** Tag-based code annotations. Comments matching configured regex patterns get colored gutter markers, text highlighting, and a sidebar tree view for navigation. The lightweight scratch-annotation layer of your audit workflow.

**Commands (Command Palette):**

| Command | What |
|---|---|
| `inlineBookmarks.showSelectBookmark` | Filterable bookmark picker |
| `inlineBookmarks.jumpToNext` | Jump to next bookmark in file |
| `inlineBookmarks.jumpToPrevious` | Jump to previous bookmark in file |
| `inlineBookmarks.setTreeViewFilterWords` | Filter the sidebar by trigger words |
| `inlineBookmarks.scanWorkspace` | Scan whole workspace for bookmark tags |
| `inlineBookmarks.debug.state.reset` | Clear extension cache (if sidebar gets stuck) |

**Default trigger tags** (overridden by our custom config — see Quick Reference):

| Tag | Default color | Purpose |
|---|---|---|
| `@todo` | blue | general to-do |
| `@note` | blue | general remark |
| `@remind` | blue | reminder |
| `@follow-up` | blue | follow-up |
| `@audit` | red | potential issue |
| `@audit-info` | blue | informational |
| `@audit-ok` | green | verified safe |
| `@audit-issue` | purple | referenced filed issue |

**Configuration keys** (already set in our devcontainer.json):

- `inline-bookmarks.expert.custom.words.mapping` — define your trigger regex per category
- `inline-bookmarks.expert.custom.styles` — define color + gutter color per category
- `inline-bookmarks.search.includes` / `excludes` — scope of workspace scan
- `inline-bookmarks.view.followMode` — `nearest` or `chapter` selection behavior
- `inline-bookmarks.view.exclude.gitIgnore` — hide gitignored matches

**Sidebar:** Activity bar → Inline Bookmarks view. Buttons for jump, filter, refresh, visibility toggle, workspace scan. Click any bookmark to jump.

**Full docs:** [github.com/tintinweb/vscode-inline-bookmarks](https://github.com/tintinweb/vscode-inline-bookmarks)

---

### weAudit

- **ID:** `trailofbits.weaudit`
- **Purpose:** Trail of Bits' full audit-lifecycle extension. Mark code regions as findings or notes, track audit progress per file/region, generate markdown reports, create GitHub/GitLab issues from findings. Designed for real engagements, not just scratch annotation.

**Keyboard shortcuts (defaults — Ctrl on Windows/Linux):**

| Shortcut | Action |
|---|---|
| `Ctrl/Cmd + 3` | Add selected code to findings |
| `Ctrl/Cmd + 4` | Add selected code to notes |
| `Ctrl/Cmd + 5` | Delete finding under cursor |
| `Ctrl/Cmd + 6` | Edit finding under cursor |
| `Ctrl/Cmd + 7` | Mark current file as reviewed |
| `Ctrl/Cmd + Shift + 7` | Mark region as reviewed |
| `Ctrl/Cmd + 8` | Copy permalink for selected region |
| `Ctrl/Cmd + 9` | Copy client permalink for selected region |
| `Ctrl/Cmd + 0` | Navigate to next partially audited region |
| `Ctrl/Cmd + Shift + numpad 7/8/9/1/2/3/5` | Boundary editing controls |

**Command Palette:**

- `weAudit: New Finding from Selection`
- `weAudit: New Note from Selection`
- `weAudit: Mark File as Reviewed`
- `weAudit: Mark Region as Reviewed`
- `weAudit: Navigate to Next Partially Audited Region`
- `weAudit: Add Region to a Finding` — group multiple code regions under one finding
- `weAudit: Edit Finding Boundary` — adjust highlighted range via inline CodeLens
- `weAudit: Show Daily Log`
- `weAudit: Toggle Findings Highlighting`
- `weAudit: Search and Filter Findings`
- `weAudit: Export Findings as Markdown`

**Right-click menu:** `weAudit: Copy Permalink` (multiple variants for different region types).

**Sidebar panels:**

| Panel | What it shows |
|---|---|
| List of Findings | All findings + notes; resolve, create remote issues, copy permalinks; flat or by-file view |
| Resolved Findings | Resolved entries with restore option |
| weAudit Files | Findings from multiple users (team audits) with per-user visibility toggle |
| Daily Log | Day-by-day log of marked files and LOC reviewed |

**Data persistence:** Each user's findings stored in `.vscode/$USERNAME.weaudit` (per-user files enable team collaboration via git or file sharing).

**Workflows:**

- **First-pass:** Use Inline Bookmarks (`@audit`) for scratch tags.
- **Promotion:** Confirmed findings → select code → `Cmd+3` → fill in Finding Details from sidebar.
- **Coverage:** Mark files as reviewed (`Cmd+7`) as you finish them. Use `Cmd+0` to jump to next un-reviewed region.
- **Reporting:** Run `weAudit: Export Findings as Markdown` at audit end; paste into your report template.
- **Remote issues:** From any finding in the sidebar, "Open Remote Issue" creates a pre-filled GitHub/GitLab issue.

**Full docs:** [github.com/trailofbits/vscode-weaudit](https://github.com/trailofbits/vscode-weaudit)

---

### GitLens

- **ID:** `eamodio.gitlens`
- **Purpose:** Surfaces git history inline. Essential for auditing unfamiliar code — answers "who wrote this, when, why" without leaving the editor.

**Active commands (Command Palette):**

| Command | Purpose |
|---|---|
| `GitLens: Toggle Line Blame` | Show/hide inline blame on cursor line |
| `GitLens: Toggle File History` | Open file history view in sidebar |
| `GitLens: Open Line History` | Right-click a line → show commits touching that line only |
| `GitLens: Open Changes with Previous Revision` | Diff current file vs. previous commit |
| `GitLens: Toggle Git CodeLens` | Show/hide "N authors • M commits" annotations above functions |
| `GitLens: Search Commits` | Search by message, author, file, or code change |

**Sidebar (activity bar → GitLens icon):**

- **GitLens Inspect** — File History, Line History, Search & Compare
- Revisions, branches, tags, stashes, remotes

**Hover behavior:** Hover any line for full commit details (author, date, message, files changed, links to diff/commit/GitHub).

**Audit use cases:**

- "Why is this here?" → blame + commit message
- "Was this auth check recently added?" → line history
- "What changed in the last refactor?" → compare with previous revision
- "When was function X introduced?" → search commits

**Full docs:** [github.com/gitkraken/vscode-gitlens](https://github.com/gitkraken/vscode-gitlens) (skip the GitLens+/Pro feature pages — free tier has everything for audit work)

---

### Todo Tree

- **ID:** `gruntfuggly.todo-tree`
- **Purpose:** Aggregates every `TODO`, `FIXME`, `BUG` (and configurable extras) in the workspace into a sidebar tree. **Auditor's use:** developer-written TODOs often signal known-broken code worth investigating first.

**Default trigger tags:** `TODO`, `FIXME`, `BUG`

**Commands (Command Palette):**

| Command | What |
|---|---|
| `Todo Tree: Add Tag` | Add a new trigger tag |
| `Todo Tree: Remove Tag` | Remove a trigger tag |
| `Todo Tree: Export Tree` | Save the tree to file |
| `Todo Tree: Switch Scope` | Change scope (workspace/file/etc.) |
| `Todo Tree: Go To Next` / `Go To Previous` | Navigate between tags |
| `Todo Tree: Reset Folder Filter` | Clear active filter |

**Sidebar buttons:** collapse/expand all, flat/tags/tree view, group by tag or file, filter, refresh, scan options (open files / current file / workspace), reveal current file, export tree.

**Configuration:**

- `todo-tree.general.tags` — list of trigger tags
- `todo-tree.highlights.defaultHighlight` — base color/style config
- `todo-tree.highlights.customHighlight` — per-tag overrides
- `todo-tree.highlights.useColourScheme` + scheme arrays — preset palettes

**Caveat:** Needs ripgrep available on PATH inside the container (it's pre-installed in the Cyfrin claude image as `rg`).

**Full docs:** [github.com/Gruntfuggly/todo-tree](https://github.com/Gruntfuggly/todo-tree)

---

### Better Comments

- **ID:** `aaron-bond.better-comments`
- **Purpose:** Color-codes comments by single-character prefix. Lightweight complement to Inline Bookmarks for `!`, `?`, `*` notes (Inline Bookmarks also handles these via our custom config, so the two extensions paint the same color).

**Default tags:**

| Prefix | Color | Effect |
|---|---|---|
| `!` | red `#FF2D00` | alert |
| `?` | blue `#3498DB` | query |
| `*` | green `#98C379` | highlight |
| `todo` | orange `#FF8C00` | task |
| `//` | gray `#474747` + strikethrough | commented-out code |

**Configuration key:** `better-comments.tags` — JSON array of tag objects (`tag`, `color`, `strikethrough`, `underline`, `backgroundColor`, `bold`, `italic`).

**No Command Palette commands or shortcuts** — purely passive styling based on comment prefix.

**Full docs:** [github.com/aaron-bond/better-comments](https://github.com/aaron-bond/better-comments)

---

### Graphviz Interactive Preview

- **ID:** `tintinweb.graphviz-interactive-preview`
- **Purpose:** Interactive zoom/pan/search preview for Graphviz `.dot` files. Slither outputs call graphs and inheritance graphs in `.dot` format (`slither . --print call-graph`, `slither . --print inheritance-graph`); this extension renders them.

**Commands:**

| Command | How |
|---|---|
| `> graphviz preview` | Command Palette |
| `Preview Graphviz / Dot (beside)` | Right-click a `.dot` file |
| Preview button | Editor title bar when a `.dot` file is open |

**Programmatic command:** `graphviz-interactive-preview.preview.beside` (renamed from the older `interactive-graphviz.preview.beside` in v0.0.8).

**Keyboard:** `Escape` deselects highlighted edges after interactive tracing.

**Audit workflow:** Run Slither's graph-print commands → open generated `.dot` files in this preview → trace function call paths visually.

**Full docs:** [github.com/tintinweb/vscode-interactive-graphviz](https://github.com/tintinweb/vscode-interactive-graphviz)

---

### Markdown Preview Enhanced (MPE)

- **ID:** `shd101wyy.markdown-preview-enhanced`
- **Purpose:** Rich preview for markdown — supports Mermaid, PlantUML, math (KaTeX), code highlighting, custom CSS, export to HTML/PDF. Use for previewing and exporting audit reports.

**Shortcuts:**

| Shortcut | Action |
|---|---|
| `Ctrl + Shift + M` | Toggle preview |
| `Ctrl + Shift + S` | Sync preview ↔ source |
| `Cmd + =` / `Cmd + -` / `Cmd + 0` | Zoom in / out / reset |

**Capabilities for audit reports:**

- **PDF export** — for finalized, distribution-ready reports
- **HTML export** — for hosted reports
- **Mermaid diagrams** — embed via ```` ```mermaid ```` fenced blocks (attack flow sequence diagrams, system topology)
- **PlantUML diagrams** — embed via ```` ```plantuml ```` (requires `plantuml.com` allowlist or local jar)
- **Auto scroll sync** between editor and preview

**Audit context:** PlantUML default rendering sends diagram source to `plantuml.com`. **Do not use the default if your diagrams contain confidential audit content** — either set up a local PlantUML jar or use Mermaid (renders entirely in browser, no external service).

**Full docs:** [shd101wyy.github.io/markdown-preview-enhanced](https://shd101wyy.github.io/markdown-preview-enhanced/)

---

### Markdown All in One (MAIO)

- **ID:** `yzhang.markdown-all-in-one`
- **Purpose:** Editing assists for markdown — bold/italic/strikethrough shortcuts, smart list continuation, table formatting, in-file TOC generation, link autocomplete. Complement to MPE (MPE = view, MAIO = edit).

**Text formatting:**

| Shortcut | Action |
|---|---|
| `Ctrl + B` | Toggle bold |
| `Ctrl + I` | Toggle italic |
| `Alt + S` | Toggle strikethrough (Windows) |
| `Ctrl + Shift + V` | Toggle preview |

**Heading navigation:**

| Shortcut | Action |
|---|---|
| `Ctrl + Shift + ]` | Heading uplevel (e.g., `##` → `#`) |
| `Ctrl + Shift + [` | Heading downlevel |

**Table & list editing:**

| Shortcut / Command | Action |
|---|---|
| `Ctrl + Shift + I` (Linux) | Format current table |
| `Enter` (in a list) | Auto-continue list with same marker |
| `Tab` / `Shift+Tab` (in a list) | Indent / outdent |
| `Markdown All in One: Toggle list` | Cycle marker through `-`, `*`, `+`, `1.`, `1)` |
| `Alt + C` | Check/uncheck task list item |

**TOC commands (Command Palette):**

- `Markdown All in One: Create Table of Contents`
- `Markdown All in One: Update Table of Contents`
- `Add/Update section numbers`
- `Remove section numbers`

**Full docs:** [github.com/yzhang-gh/vscode-markdown](https://github.com/yzhang-gh/vscode-markdown)

---

## Notes & Caveats

- **Keyboard shortcuts shown** are defaults. Rebind via VSCode's keybinding editor (`Ctrl+K Ctrl+S`).
- **Some extensions bundle others** (Solidity Visual Developer pulls in 6 others via `extensionPack` / `extensionDependencies`). Don't be surprised by extras appearing after install.
- **Comments in JSON config files:** VSCode tolerates `// comment` in devcontainer.json (JSONC). The `lair` CLI uses strict-JSON `jq` which doesn't. Never put inline comments in `.devcontainer/devcontainer.json` — they crash scaffolding.
- **Firewall-aware tools:** Any extension that fetches resources from the internet (extension marketplace, PlantUML server, Solidity compiler binaries) will fail with `ETIMEDOUT` inside the hardened container unless its hosts are allowlisted in `init-firewall.sh`. Pattern: identify host from error → add to `domains=(...)` array → re-run firewall script in container OR rebuild.
- **GitLens+/Pro features** are paid. The free tier covers everything in this doc.
- **Many command names** I documented from each extension's README. If a Command Palette name here doesn't resolve, the extension may have renamed it — `Ctrl+Shift+P` and type partial names to discover.
