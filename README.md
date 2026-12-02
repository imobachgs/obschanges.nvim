# obschanges.nvim

A Neovim plugin for (open)SUSE `.changes` files, built on the
[tree-sitter-obschanges](https://github.com/imobachgs/tree-sitter-obschanges) grammar.

It conforms to the
[editor-behavior](https://github.com/imobachgs/tree-sitter-obschanges/blob/main/docs/editor-behavior.md)
specification, version 1.0. The Emacs counterpart is
[obschanges-ts-mode](https://github.com/imobachgs/obschanges-ts-mode).

## Requirements

- Neovim 0.10 or later.
- The `obschanges` tree-sitter parser.

## Installation

With the built-in plugin manager (`vim.pack`, Neovim 0.12 or later), in your `init.lua`:

```lua
vim.pack.add({
  'https://github.com/imobachgs/obschanges.nvim',
  'https://github.com/nvim-treesitter/nvim-treesitter', -- optional, to install the parser
})

-- Optional; only needed to add or override reference prefixes.
require('obschanges').setup({
  references = { bnc = 'https://bugzilla.novell.com/show_bug.cgi?id={id}' },
})
```

On Neovim 0.10 and 0.11, use any plugin manager, or add the repository to your `packpath`.

Files ending in `.changes` get the `obschanges` filetype automatically.

### Installing the parser

With [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) (main branch) the plugin
registers the parser, so this is enough:

```vim
:TSInstall obschanges
```

Without it, build the grammar yourself and put the result in a `parser/` directory of your runtime
path:

```sh
git clone https://github.com/imobachgs/tree-sitter-obschanges
cc -shared -fPIC -O2 -I tree-sitter-obschanges/src tree-sitter-obschanges/src/parser.c \
  -o ~/.local/share/nvim/site/parser/obschanges.so
```

If the parser is missing, the plugin shows one message and the buffer stays editable.

## Highlighting

The plugin ships `queries/obschanges/highlights.scm`. It uses standard captures only, so any
colorscheme works. Plain text is not styled.

| Node | Capture |
|------|---------|
| `separator`, the `-` in `header` | `@punctuation.delimiter` |
| `dow`, `month`, `tz` | `@constant` |
| `dom`, `time`, `year` | `@number` |
| `name` (inside `author`) | `@function` |
| `email` | `@comment.documentation` |
| `bullet` | `@punctuation.special` |
| `reference` | `@markup.link.label` |

## Reference links

References such as `bsc#12345` are links. These prefixes work out of the box: `bsc`, `boo`, `jsc`,
`gh` (`gh#owner/repo#42`) and `CVE` (`CVE-2024-12345`). `bnc` and `fate` have no default.

Press `gx` on a resolvable reference to open it in your browser, or run `:ObschangesFollow` (also
available as `<Plug>(obschanges-follow)`). On anything else the command reports that there is no
reference with a known URL at the cursor. References with an unknown prefix are highlighted but
are not links.

Add your own prefixes, or override a default, with `references`: a table from prefix (case
sensitive) to a URL template (`{id}` is the text after `#`) or to a function that receives the whole
reference text and returns a URL or nil. Errors in a function are reported once and the reference
is not a link.

```lua
require('obschanges').setup({
  references = {
    bnc = 'https://bugzilla.novell.com/show_bug.cgi?id={id}',
    abc = function(text) return 'https://tracker.example/' .. text:match('#(.*)') end,
  },
})
```

Set `references = false` to turn off the links (highlighting is not affected).

## Updating the datetime

`:ObschangesNow` replaces the datetime in the header of the entry at the cursor with the current
time, in UTC and in the format of changes files (`Wed Dec  2 07:06:28 UTC 2026`). Nothing else in
the entry changes, it is one undo step, and it reports an error when the cursor is not in an entry
with a datetime.

No key is bound to it by default. Bind it to whatever you like:

```lua
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'obschanges',
  callback = function(ev)
    vim.keymap.set('n', '<localleader>d', '<Plug>(obschanges-now)', { buffer = ev.buf })
  end,
})
```

## Navigation

Each entry is a navigable unit.

- `]]` and `[[` move to the start of the next and previous entry (counts work). They are
  buffer-local. Bind `<Plug>(obschanges-next-entry)` and `<Plug>(obschanges-prev-entry)` for other
  keys.
- `:ObschangesOutline` lists the entries in the location list, in file order, each labelled
  `<datetime> — <author name>` (for example `Wed Dec  2 07:06:28 UTC 2026 — Jane Doe`).
- `require('obschanges').entries(buf)` returns the same entries as `{ label, lnum }` tables, to
  feed a picker of your choice.

## Tests

```sh
OBSCHANGES_PARSER_DIR=/path/to/runtime-dir-with-parser make test
```

Tests that need the parser are skipped when it is not found.
