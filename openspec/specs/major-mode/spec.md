# major-mode Specification

## Purpose

Associates OBS changes files with the `obschanges` filetype and tree-sitter grammar so all other
features have a parsed tree to work on.

## Requirements

### Requirement: Filetype detection
The plugin SHALL set the filetype `obschanges` for files whose names end in `.changes`.

#### Scenario: Opening a changes file
- **WHEN** the user opens `foo.changes`
- **THEN** the buffer's filetype is `obschanges`

#### Scenario: Other files
- **WHEN** the user opens `foo.txt`
- **THEN** the filetype is not `obschanges`

### Requirement: Grammar association
Buffers of filetype `obschanges` SHALL be parsed with the tree-sitter language `obschanges`.

#### Scenario: Parser started
- **WHEN** a `.changes` buffer is opened and the parser is installed
- **THEN** a tree-sitter parser for `obschanges` is active on the buffer

### Requirement: Missing grammar
If the `obschanges` parser is not installed, the plugin SHALL show one clear message explaining how
to install it and SHALL leave the buffer editable without raising errors.

#### Scenario: Parser not installed
- **WHEN** a `.changes` buffer is opened without the parser
- **THEN** a message names the missing grammar and how to install it, and editing works normally

### Requirement: Conformance statement
The README SHALL state that the plugin conforms to editor-behavior version 1.0.

#### Scenario: README
- **WHEN** a user reads the README
- **THEN** it names "editor-behavior" version 1.0
