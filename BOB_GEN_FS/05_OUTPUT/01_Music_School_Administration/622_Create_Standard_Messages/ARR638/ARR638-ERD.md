# Create Standard Messages
## Entity Relationship Diagram (Business View)
> **Module:** Create Standard Messages (ARR638CL / ARR638)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** ARCLTR, MENUCTL, ARR638FM (display)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Letter Text | ARCLTR | Letter number + line sequence | The standard message letters of the Credit & Collections area; read into the subfile, written back on accept, deleted by Cmd 24 |
| Delinquency Level | (fixed value set defined in the program source, not a physical file) | Level value | The 24 allowed ageing levels (0-360) a standard message letter can carry |
| Menu Control | MENUCTL | Control key | Single control record supplying the screen title and command-line text |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    DELINQUENCY_LEVEL ||--o{ LETTER_TEXT : "levels the standard messages"
    MENU_CONTROL ||--o{ LETTER_TEXT : "titles the screens for"

    LETTER_TEXT {
        number LetterNumber
        number DelinquencyLevel
        number LineSequence
        string MessageText
    }
    DELINQUENCY_LEVEL {
        number Level
    }
    MENU_CONTROL {
        string ControlKey
        string TitleText
        string CommandLineText
    }
```

## 3. Entity Definitions

### 3.1 Letter Text (ARCLTR)

The physical file holds one record per standard message text line. The program opens it
for update; the key is the letter number plus the line sequence.

| Field | Type | Business meaning |
|---|---|---|
| Letter number | Numeric (5 digits, per the controller parameter) | The standard message letter being maintained (key part 1) |
| Line sequence | Numeric (2 digits on screen) | Position of the text line within the letter (key part 2); lines are loaded and written back in this order |
| Delinquency level | Numeric | The ageing level the standard message belongs to; validated against the fixed 24-value list; the value on screen is saved onto every line at acceptance |
| Message text | Char (65 characters on screen) | One line of the standard message wording |

### 3.2 Delinquency Level (fixed value set, no physical file)

The allowed values are hardcoded in the program source: 0, 30, 45, 60, 75, 90, 105,
120, 135, 150, 165, 180, 195, 210, 225, 240, 265, 270, 285, 300, 315, 330, 345, 360.
(24 values; 255 is not included -- the list jumps from 240 to 265.)

| Field | Type | Business meaning |
|---|---|---|
| Level | Numeric (days) | Days of delinquency a standard message letter represents; only the 24 fixed values are accepted |

### 3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | The single control record (key) |
| Title text | Char | Screen title block shown on the command screen and letter text screen |
| Command-line text | Char | Command-line area text shown on the letter text screen |

## 4. Relationship Descriptions

- **DELINQUENCY_LEVEL -- LETTER_TEXT:** every letter text record carries a delinquency
  level; the module accepts only the 24 fixed values. A delinquency level may have zero
  or more letter text records (several letters can share the same level).
- **MENU_CONTROL -- LETTER_TEXT:** the menu control record is not a business parent of
  the letters; it is shown here because it is the only other entity the module reads.
  It supplies the screen title and command-line text for the screens on which the
  letter text records are maintained.
- **LETTER_TEXT is self-aggregated by letter number:** all lines sharing a letter number
  form one standard message letter; acceptance rewrites the whole set, and Cmd 24
  deletes the whole set. There is no separate letter header entity in the staged source;
  the letter number plus delinquency level on the lines is the complete header data.

## 5. Key Design Notes

- The module writes only to the Letter Text entity (ARCLTR): update/add on Cmd 07
  accept, delete-all on Cmd 24. Menu Control is read-only (read once at start-up).
- There is no letter header record: the letter is fully described by its lines (letter
  number + delinquency level repeated per line + text). A letter exists if and only if
  at least one line exists.
- The on-screen subfile (15 lines, 14 per page) is a derived, in-session view of the
  Letter Text entity, not a stored entity.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The Delinquency Level entity is a logical entity defined by the validation list in
  the program source; it has no physical file of its own.

## 6. Known Gaps and Migration Notes

- The physical file definition (DDS) of ARCLTR is not staged; field names, lengths and
  data types above are documented from the program and display file usage only. The
  exact length/type of the letter number, line sequence, delinquency level and message
  text fields in the file is "Unable to determine from source code." beyond what the
  display file shows (65-character text, 2-digit sequence on screen).
- The menu control file (MENUCTL) is a shared CTLSRC file; only the two fields used by
  this module (title text, command-line text) are documented here.
- No work files or batch files are used by this module.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged ARR638CL.CLP, ARR638.RPG, ARR638FM.DSPF |
