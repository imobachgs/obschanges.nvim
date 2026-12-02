# reference-links Specification

## Purpose

Turns issue and CVE references in changes files into links that open in the user's browser, with
user-extensible prefix mappings.

## Requirements

### Requirement: Reference parsing
A reference text SHALL be `<prefix>#<id>`, where prefix is the text before the first `#` and id the
text after it; for `CVE-<year>-<number>` the prefix is `CVE` and the id is the whole text.

#### Scenario: Prefix split
- **WHEN** the reference is `jsc#PED-17039`
- **THEN** the prefix is `jsc` and the id is `PED-17039`

### Requirement: Default mappings
Without configuration, the prefixes `bsc`, `boo`, `jsc`, `gh` and `CVE` SHALL resolve as defined by
editor-behavior §3.3. `bnc` and `fate` SHALL have no default.

#### Scenario: Default vectors
- **WHEN** default references are resolved
- **THEN** `bsc#12345` → `https://bugzilla.suse.com/show_bug.cgi?id=12345`; `boo#7` →
  `https://bugzilla.opensuse.org/show_bug.cgi?id=7`; `jsc#PED-17039` →
  `https://jira.suse.com/browse/PED-17039`; `gh#agama-project/agama#42` →
  `https://github.com/agama-project/agama/issues/42`; `CVE-2024-12345` →
  `https://www.cve.org/CVERecord?id=CVE-2024-12345`

#### Scenario: No mapping
- **WHEN** `abc#111` or `bnc#1` is resolved with defaults
- **THEN** the result is nothing

### Requirement: User mappings
User mappings SHALL be consulted before defaults, keyed by case-sensitive prefix. A string value is
a template where every `{id}` is replaced by the id; a function value is called with the whole
reference text and returns a URL or nothing.

#### Scenario: New prefix
- **WHEN** the user maps `abc` to `https://tracker.example/{id}`
- **THEN** `abc#111` resolves to `https://tracker.example/111`

#### Scenario: Override default
- **WHEN** the user maps `bsc` to `https://mine.example/{id}`
- **THEN** `bsc#12345` resolves to `https://mine.example/12345`

#### Scenario: Function mapping
- **WHEN** the user maps `abc` to a function returning `https://x.example/1` for `abc#111`
- **THEN** `abc#111` resolves to that URL

### Requirement: Resolution errors
A function mapping that returns nothing or raises an error SHALL make the reference resolve to
nothing. Errors SHALL NOT interrupt editing or rendering and SHALL be reported once.

#### Scenario: Failing function
- **WHEN** a user function errors for `abc#1` and the reference is resolved repeatedly
- **THEN** the reference resolves to nothing, editing continues, and a single error message is shown

### Requirement: Native link gesture
A reference that resolves SHALL be openable with the editor's native follow-link gesture (`gx`),
opening the URL in the user's browser. A reference that resolves to nothing SHALL NOT be a link.

#### Scenario: Following with gx
- **WHEN** the cursor is on `bsc#12345` and the user presses `gx`
- **THEN** `https://bugzilla.suse.com/show_bug.cgi?id=12345` is opened

#### Scenario: Unresolved reference
- **WHEN** the cursor is on `bnc#1` and the user presses `gx`
- **THEN** no URL is opened for that reference

### Requirement: Follow command
The plugin SHALL provide a command to follow the reference at the cursor. If the cursor is not on a
reference that resolves, it SHALL report a clear message and do nothing.

#### Scenario: On a reference
- **WHEN** the command runs with the cursor inside `CVE-2024-12345`
- **THEN** the CVE URL is opened

#### Scenario: Not on a reference
- **WHEN** the command runs on plain text or on `bnc#1`
- **THEN** a message says there is no reference with a known URL at the cursor and nothing is opened

### Requirement: Links follow edits
Links SHALL be re-resolved when buffer text or the configured mappings change.

#### Scenario: Edited reference
- **WHEN** the user changes `bsc#1` to `abc#1` with no `abc` mapping
- **THEN** the reference is no longer a link

### Requirement: Links off with highlighting
Turning off reference highlighting SHALL also turn off reference links.

#### Scenario: Highlighting disabled
- **WHEN** reference highlighting is disabled for the buffer
- **THEN** `gx` on a reference does not open its URL
