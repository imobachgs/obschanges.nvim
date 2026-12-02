# navigation Specification

## Purpose

Makes each changes entry a navigable unit through an outline and movement between entries.

## Requirements

### Requirement: Entry outline
The plugin SHALL offer an outline of entries in file order, each labelled `<datetime text> — <author
name>`.

#### Scenario: Labels
- **WHEN** an entry has datetime `Wed Dec  2 07:06:28 UTC 2026` and author `Jane Doe`
- **THEN** its label is `Wed Dec  2 07:06:28 UTC 2026 — Jane Doe`

#### Scenario: Order and jump
- **WHEN** the outline is shown for a file with three entries and the user selects the second
- **THEN** the labels are in file order and the cursor moves to the start of the second entry

### Requirement: Entry movement
The plugin SHALL provide motions to the start of the next and previous entry.

#### Scenario: Next entry
- **WHEN** the cursor is inside entry 1 and the user moves to the next entry
- **THEN** the cursor is on the first line of entry 2

#### Scenario: Previous entry from mid-entry
- **WHEN** the cursor is inside entry 2 below its first line and the user moves to the previous
  entry
- **THEN** the cursor is on the first line of entry 2

#### Scenario: Previous entry from entry start
- **WHEN** the cursor is on the first line of entry 2 and the user moves to the previous entry
- **THEN** the cursor is on the first line of entry 1

#### Scenario: Boundaries
- **WHEN** there is no next (or previous) entry
- **THEN** the cursor does not move and no error is raised
