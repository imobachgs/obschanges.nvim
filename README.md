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

With lazy.nvim:

```lua
{ 'imobachgs/obschanges.nvim' }
```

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

## Tests

```sh
OBSCHANGES_PARSER_DIR=/path/to/runtime-dir-with-parser make test
```

Tests that need the parser are skipped when it is not found.
