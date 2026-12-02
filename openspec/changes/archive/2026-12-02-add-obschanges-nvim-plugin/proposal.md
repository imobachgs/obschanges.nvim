# Proposal

## Why

OBS `.changes` files have an editor-independent behavior contract (`docs/editor-behavior.md` v1.0 in
tree-sitter-obschanges) with Emacs as the reference implementation and Neovim as a required
counterpart. Neovim has no support today: no filetype, highlighting, reference links, datetime
command or entry navigation.

## What Changes

- New Neovim plugin (`obschanges.nvim`) that conforms to editor-behavior v1.0 and states that
  version in its README.
- Detect `*.changes` as filetype `obschanges` and bind it to the `obschanges` tree-sitter grammar.
- Ship a highlight query covering every role in section 2 of the contract; plain text stays
  unstyled.
- Resolve references (`bsc#`, `boo#`, `jsc#`, `gh#`, `CVE-`, plus user mappings as templates or
  functions) and make resolvable ones followable with `gx` and a command.
- Add `:ObschangesNow`, unbound by default, to set the datetime of the entry at the cursor to the
  current UTC time.
- Add entry navigation: an outline of `<datetime> — <author>` labels and previous/next entry
  movement.
- Add automated tests for each item of the conformance checklist (section 7).

## Capabilities

### New Capabilities
- `major-mode`: filetype detection, grammar association and parser availability handling.
- `syntax-highlighting`: highlighting of separators, header parts, bullets and references by role.
- `reference-links`: reference resolution (defaults, user overrides, errors) and following links.
- `entry-timestamp`: command that rewrites the datetime of the current entry in UTC.
- `navigation`: entry outline and previous/next entry movement.

### Modified Capabilities

None.

## Impact

- New repository content: `plugin/`, `ftplugin/`, `lua/obschanges/`, `queries/obschanges/`,
  `tests/`, `README.md`.
- Requires Neovim ≥ 0.10 (tree-sitter API, `vim.ui.open`) and the `obschanges` parser; no other
  runtime dependency.
- Reference implementation (`obschanges-ts-mode`) is read-only input; it is not changed.
