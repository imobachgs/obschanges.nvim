# syntax-highlighting Specification

## Purpose

Gives each syntactic part of a changes file a theme-friendly highlight so entries are easy to scan,
without styling plain text.

## Requirements

### Requirement: Highlight roles
The plugin SHALL highlight nodes using only standard tree-sitter captures: `separator` and the `-`
in `header` as `@punctuation.delimiter`; `dow`, `month`, `tz` as `@constant`; `dom`, `time`, `year`
as `@number`; `name` inside `author` as `@function`; `email` as `@comment.documentation`; `bullet`
as `@punctuation.special`; `reference` as `@markup.link.label`.

#### Scenario: Header parts
- **WHEN** a buffer contains `Wed Dec  2 07:06:28 UTC 2026 - Jane Doe <jane@example.com>`
- **THEN** `Wed`, `Dec`, `UTC` are `@constant`; `2`, `07:06:28`, `2026` are `@number`; `Jane Doe` is
  `@function`; `jane@example.com` is `@comment.documentation`; the `-` is `@punctuation.delimiter`

#### Scenario: Separator, bullet and reference
- **WHEN** an entry has a `-----` separator, a `- ` bullet and `bsc#12345`
- **THEN** the separator is `@punctuation.delimiter`, the bullet is `@punctuation.special` and the
  reference is `@markup.link.label`

### Requirement: Plain text unstyled
Text outside the listed nodes SHALL NOT receive any highlight.

#### Scenario: Item prose
- **WHEN** a bullet contains ordinary words
- **THEN** those words have no highlight captures

### Requirement: Unresolved references keep highlighting
A reference that resolves to nothing SHALL still be highlighted as a reference.

#### Scenario: Unknown prefix
- **WHEN** the text `bnc#1` appears with default configuration
- **THEN** it is highlighted as a reference
