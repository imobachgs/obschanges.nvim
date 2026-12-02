# Design

## Context

Greenfield repo. Behavior is fixed by editor-behavior v1.0 (see specs); the Emacs
`obschanges-ts-mode` is the reference for algorithms: reference resolution (prefix/id split,
user-then-default lookup, `{id}` templates, `condition-case` around user functions), datetime
replacement (find `change` ancestor, replace only the `datetime` node, adjust cursor by length
delta) and entry labels (`datetime text — author name`). Neovim ≥ 0.10 provides `vim.treesitter`,
`vim.ui.open` and extmarks.

## Goals / Non-Goals

**Goals:** conform to v1.0 with Neovim-native features; no hard dependencies besides the parser;
testable headlessly.

**Non-Goals:** bundling/compiling the grammar, folding (MAY), a mandatory picker UI, a default key
for the datetime command, bnc/fate defaults.

## Decisions

- **Layout**: `ftplugin/obschanges.lua` (buffer setup), `plugin/obschanges.lua` (commands,
  filetype), `lua/obschanges/{init,config,references,timestamp,navigation}.lua`,
  `queries/obschanges/highlights.scm`. Pure logic (resolve, format) lives in modules free of buffer
  state so tests call it directly.
- **Filetype**: `vim.filetype.add({ extension = { changes = 'obschanges' } })` — native, no autocmd.
  Alternative `ftdetect` file rejected: equivalent but less idiomatic on 0.10+.
- **Parser**: `vim.treesitter.start(buf, 'obschanges')` in ftplugin, guarded by
  `pcall(vim.treesitter.language.add, 'obschanges')`; on failure emit one `vim.notify` pointing at
  installation. Also register the parser with nvim-treesitter on `User TSUpdate`
  (`https://github.com/imobachgs/tree-sitter-obschanges`) so `:TSInstall obschanges` works; no hard
  dependency on it.
- **Highlights**: ship our own `queries/obschanges/highlights.scm`, using only standard
  captures so any theme works and no plugin-specific highlight groups are defined. Mapping:
  `separator` and header `-` → `@punctuation.delimiter`; `dow`, `month`, `tz` → `@constant`; `dom`,
  `time`, `year` → `@number`; `name` → `@function`; `email` → `@comment.documentation`; `bullet` →
  `@punctuation.special`; `reference` → `@markup.link.label`. `name` and `email` deliberately differ
  from the grammar's `highlights.scm` (`@string.special`, `@string.special.url`): they follow the
  Emacs mode, and avoid link-like styling on emails, which are not clickable. Plain text has no
  captures, so it is unstyled. Alternative: custom `Obschanges*` groups linked to standard ones —
  rejected as extra configuration surface.
- **Reference scan**: query `(reference) @ref` over the parsed tree; resolved references get an
  extmark in a plugin namespace carrying `url = <url>`. Neovim's `gx` (0.11+) reads `url` extmarks
  at the cursor, giving the native gesture. For 0.10, a buffer-local `gx` mapping that calls the
  follow function is installed as a fallback. Re-scan on `TextChanged`/`TextChangedI` (debounced via
  `vim.schedule`/timer) and when `setup()` changes mappings. Alternative: decoration provider —
  rejected as more complex for a short-lived annotation need.
- **Follow command**: `:ObschangesFollow` finds the `reference` node at the cursor via
  `vim.treesitter.get_node`, resolves its text and calls `vim.ui.open`; otherwise `vim.notify` "No
  reference with a known URL at cursor". Hover URL display: SHOULD-level, not provided in this
  change beyond the command's message; recorded as a known gap.
- **Disable references**: option `references = false` (buffer-local var
  `vim.b.obschanges_references`) skips the scan, clears extmarks and drops the `gx` fallback;
  highlight query keeps a separate injection-free capture so the highlight toggle and links share
  one switch.
- **Resolution**: port the Emacs algorithm. `gh` and `CVE` are built-in functions; others are `{id}`
  templates. `config.references` is a `table<string, string|fun(text):string?>`, looked up first.
  User function wrapped in `pcall`; first failure per (prefix, message) reported once through
  `vim.notify_once`.
- **Datetime**: format from `os.date('!*t')`/manual English tables (never `os.date('%a')`, which is
  locale dependent), `string.format('%s %s %2d %02d:%02d:%02d UTC %d')`. Clock is injectable
  (`config`/module function) for tests. Edit via a single `nvim_buf_set_text` over the node's range
  (one undo step); cursor is restored using the same delta rule as Emacs. Command `:ObschangesNow`;
  no mapping created; `<Plug>(obschanges-now)` offered for easy binding.
- **Navigation**: `change` nodes via a tree-sitter query. Motions `]]`/`[[` buffer-local (default
  maps for navigation are allowed by §6) plus `<Plug>` targets; outline through `vim.fn.setloclist`
  (`:ObschangesOutline` opens the location list, native and picker-agnostic) and a
  `require('obschanges').entries(buf)` API returning `{label, lnum}` for pickers. Alternative:
  custom picker — rejected as non-native.

## Risks / Trade-offs

- `gx` behavior differs between 0.10 and 0.11 → fallback mapping, CI against both.
- Stale tree during fast typing → re-scan is debounced and reads a freshly parsed tree
  (`parser:parse()`).
- Parser not installed makes everything inert → single message, no errors; tests skip with a clear
  reason when missing.
- No hover URL → documented; command message and `gx` cover the MUSTs.
