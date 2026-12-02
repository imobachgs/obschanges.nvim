# entry-timestamp Specification

## Purpose

Lets the user refresh the datetime of a changes entry to the current UTC time in the canonical
format.

## Requirements

### Requirement: Now command without default key
The plugin SHALL provide a command that sets the datetime of the entry containing the cursor to the
current time, and SHALL NOT bind any key to it by default.

#### Scenario: No mapping
- **WHEN** the plugin is loaded with default configuration
- **THEN** the command exists and no key mapping invokes it

### Requirement: Datetime format
The new text SHALL be `<dow> <month> <day> <HH:MM:SS> UTC <year>`, with English abbreviated weekday
and month, the day space-padded to two characters, and the time in UTC, independent of locale and
timezone.

#### Scenario: Format vectors
- **WHEN** the instant is 2026-12-02 07:06:28 UTC, 2026-12-15 07:06:28 UTC, or 2027-01-05 07:06:28
  UTC
- **THEN** the text is `Wed Dec  2 07:06:28 UTC 2026`, `Tue Dec 15 07:06:28 UTC 2026`, or `Tue Jan
  5 07:06:28 UTC 2027` respectively

#### Scenario: Foreign locale and timezone
- **WHEN** the user's locale is non-English and the timezone is not UTC
- **THEN** the produced text is identical to the vector

### Requirement: Only the datetime changes
Only the text of the `datetime` node of the entry containing the cursor SHALL be replaced; the
author, other entries and the rest of the buffer SHALL remain unchanged.

#### Scenario: Header update
- **WHEN** the command runs at 2026-12-02 07:06:28 UTC in an entry headed `Tue Dec  1 10:00:00 UTC
  2026 - John Roe <john@example.com>`
- **THEN** the header becomes `Wed Dec  2 07:06:28 UTC 2026 - John Roe <john@example.com>` and
  nothing else changes

#### Scenario: Several entries
- **WHEN** the buffer has three entries and the cursor is in the second
- **THEN** only the second entry's datetime changes

### Requirement: Outside an entry
If the cursor is in no `change` node, or the entry has no `datetime`, the command SHALL report a
clear message and leave the buffer unchanged.

#### Scenario: Cursor before first entry
- **WHEN** the command runs in a buffer region outside any entry
- **THEN** a message is shown and the buffer text is identical

### Requirement: Cursor and undo
The cursor SHALL keep its place relative to the surrounding text, and the update SHOULD be a single
undoable edit.

#### Scenario: Undo
- **WHEN** the command runs and the user undoes once
- **THEN** the original datetime is restored
