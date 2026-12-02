# Tasks

## 1. Scaffolding and filetype

- [x] 1.1 Create `plugin/`, `ftplugin/`, `lua/obschanges/`, `queries/obschanges/`, `tests/` and a
  headless test runner (plenary or plain `nvim -l`); verify a trivial test runs with one command.
- [x] 1.2 Register `*.changes` → `obschanges` and start the parser in `ftplugin`, with a once-only
  missing-grammar message and nvim-treesitter `User TSUpdate` registration; verify with a test that
  a `.changes` buffer has the filetype, an active `obschanges` parser, and that a missing parser
  yields one message and no error.
- [x] 1.3 Add README with install, parser setup and the "conforms to editor-behavior 1.0" statement;
  verify the README contains that line.

## 2. Highlighting

- [ ] 2.1 Write `queries/obschanges/highlights.scm` for every role in the highlight spec; verify
  with a test using `vim.treesitter.query` captures on a sample file for each role and that item
  prose has no capture.
- [ ] 2.2 Document the highlight role mapping in README; verify it lists each role.

## 3. Reference links

- [ ] 3.1 Implement `references.resolve` (defaults, `gh`/`CVE` rules, user templates/functions,
  pcall + once-only error report); verify with unit tests for every §3.5 vector, user override,
  unknown prefix, `bnc#1`, function returning nil and function raising.
- [ ] 3.2 Add the reference scan with `url` extmarks, re-scan on text change and mapping change, and
  the `references = false` switch; verify tests: resolvable ref has a url extmark, unresolved has
  none, editing `bsc#1`→`abc#1` removes it, disabling removes all.
- [ ] 3.3 Add `:ObschangesFollow`, `<Plug>(obschanges-follow)` and the 0.10 `gx` fallback; verify
  tests with `vim.ui.open` stubbed: opens the URL on a resolvable ref, reports a message and opens
  nothing on `bnc#1` and plain text.
- [ ] 3.4 Document `setup({ references = ... })` with template and function examples; verify
  examples run in a test.

## 4. Datetime command

- [ ] 4.1 Implement the pure formatter with locale-independent English names and an injectable
  clock; verify the three §4 vectors, also under `LC_ALL=de_DE.UTF-8` and a non-UTC `TZ`.
- [ ] 4.2 Implement `:ObschangesNow` with entry lookup, single `nvim_buf_set_text`, cursor
  preservation, error message outside an entry or without datetime, and no default mapping; verify
  the §4 example entry, multi-entry isolation, error with unchanged buffer, single `u` undo, and
  that no mapping to the command exists.
- [ ] 4.3 Document the command and a `<Plug>` binding example; verify README snippet matches the
  command name.

## 5. Navigation

- [ ] 5.1 Implement `entries(buf)` returning `{label, lnum}` with `<datetime> — <author>` labels,
  and `:ObschangesOutline` filling the location list; verify the label vector and file order on a
  three-entry file.
- [ ] 5.2 Implement next/previous entry motions (`]]`, `[[`, `<Plug>` targets) with boundary no-ops;
  verify tests for next, previous from mid-entry, previous from entry start and both boundaries.
- [ ] 5.3 Document navigation in README; verify keys and commands are listed.

## 6. Integration

- [ ] 6.1 Run the full test suite on Neovim 0.10 and latest stable with the grammar installed and
  walk the conformance checklist (§7 items 1–7) against the tests; verify every item maps to at
  least one passing test.
