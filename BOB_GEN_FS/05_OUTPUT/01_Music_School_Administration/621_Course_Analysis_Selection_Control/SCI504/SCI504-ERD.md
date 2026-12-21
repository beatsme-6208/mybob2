# Course Analysis Selection Control
## Entity Relationship Diagram (Business View)
> **Module:** Course Analysis Selection Control (SCI504, RPG only, no CLP)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC (staged files: SCI504.RPG, SCI504FM.DSPF; file definitions for SCISEL/SCICTL not staged)
> **Physical Files:** SCI504FM, MENUCTL, SCICTL, SCISEL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Selection Control | SCISEL | Selection code (3-digit) | The code table maintained by this module (add, edit, delete); only file updated |
| Selection Control Usage | SCICTL | Not keyed in this module (full sequential scan; related inquiry programs SCI500/SCI600 chain it on a user identifier) | Deletion guard: up to six selection code slots per record |
| Menu Control | MENUCTL | Control key ('1') | Supplies the two screen header texts |

## 2. ERD Diagram

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SELECTION_USAGE ||--o{ SELECTION_CONTROL : "references via six code slots"

    SELECTION_CONTROL {
        string SelectionCode
        string SelectionDescription
        string ShortDescription
        string CodeType
        string PercentageFlag
        int AccessLevel
        int AccessControl
    }
    SELECTION_USAGE {
        string UsageRecordKey
        string ReferencedCode1
        string ReferencedCode2
        string ReferencedCode3
        string ReferencedCode4
        string ReferencedCode5
        string ReferencedCode6
    }
    MENU_CONTROL {
        string ControlKey
        string CentreControlText
        string ControlScreenText
    }
```

Note: MENU_CONTROL is a standalone lookup with no relationship to the other two
entities in this module.

## 3. Entity Definitions

### 3.1 Selection Control (SCISEL)

| Field | Type | Business meaning |
|---|---|---|
| SCICOD | Numeric (3) | Selection control code (key) |
| SCIDSC | Char | Selection description (mandatory, non-blank) |
| SCID10 | Char | Short description (mandatory, non-blank) |
| SCITYP | Char | Code type (free text, not validated in this module) |
| SCIPER | Char (1) | Percentage flag; must be 'Y' or 'N' |
| SCILVL | Packed (1,0) | Access level; must be 1 to 9 (default 1 for new records) |
| SCIALW | Packed (1,0) | Access control; must be 1 to 9 (default 1 for new records) |

Field lengths of the character fields are defined by the file record, which is not
staged ("Unable to determine from source code."); the display file takes its lengths
from the file by reference.

### 3.2 Selection Control Usage (SCICTL)

| Field | Type | Business meaning |
|---|---|---|
| (record key) | Not traceable | Not keyed in this module; the related inquiry programs SCI500 and SCI600 (staged) chain this file on a user identifier |
| SCISL1 | Char | Selection code slot 1 (one of up to six referenced codes) |
| SCISL2 | Char | Selection code slot 2 |
| SCISL3 | Char | Selection code slot 3 |
| SCISL4 | Char | Selection code slot 4 |
| SCISL5 | Char | Selection code slot 5 |
| SCISL6 | Char | Selection code slot 6 |

Each record is an inquiry control record holding up to six selection codes. A code in
any slot of any record blocks deletion of that code.

### 3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record key; the module chains key '1' |
| CTLCTR | Char (40) | Centre control text shown at the top of both screens |
| CTLSCR | Char (78) | Full-width control screen text shown across line 22 of both screens |

## 4. Relationship Descriptions

- **SELECTION_USAGE -- SELECTION_CONTROL:** each selection control usage (inquiry
  control) record references up to six selection codes through its six code slots. The
  reference is the only referential link in this module: the module scans the whole
  usage file before a delete and blocks the deletion if the code appears in any slot.
  No other integrity check is performed (for example, a new code can be written even
  if it is not referenced anywhere).
- **MENU_CONTROL:** standalone control record (key '1') that supplies the screen
  header texts; it has no data relationship to the selection code table.

## 5. Key Design Notes

- This module is the single writer of the Selection Control table (the file is opened
  for update with additions allowed); everything else in the module is read-only.
- The Selection Control Usage file is read here only for the deletion guard, using a
  full sequential scan from the first record (SETLL low-value), stopping at the first
  referencing record.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The display file (SCI504FM) is a presentation object, not a business entity; it
  binds the two screens to the Selection Control fields by reference.

## 6. Known Gaps and Migration Notes

- File definitions (DDS) for SCISEL and SCICTL are not staged: exact keys, field
  lengths, and any audit fields are "Unable to determine from source code."
- The SCICTL record key is not used by this module; its identity is inferred from the
  related inquiry programs SCI500/SCI600 (staged), which chain it on a user
  identifier.
- The consumers of the stored attributes (percentage flag, access level, access
  control, code type) are the SCI inquiry programs; their interpretation of these
  values is outside this module's staged source.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SCI504.RPG and SCI504FM.DSPF |
