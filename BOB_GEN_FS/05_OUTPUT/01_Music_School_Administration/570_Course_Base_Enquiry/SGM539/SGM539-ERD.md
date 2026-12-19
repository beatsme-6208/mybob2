# Course Base Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)

## 1. Entity Overview

| Business Entity | Physical File | Availability | Key | Role in this module |
|---|---|---|---|---|
| Course Base | SGMBSE | Available (staged) | Course base + sub-base + category + sub-category number (4-level unique) | Central -- the only data file; browsed in key order from the start values; selection source |
| System Control | MENUCTL | Available (CTLSRC) | (accessed by position) | Screen header and footer text, read once at start |

This module reads exactly two files. There are no cross-file chains: the course base
record is self-contained (its name, status, finance account and audit fields are all on
the same record).

## 2. ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_BASE {
        numeric CourseBaseNo PK
        numeric SubBaseNo PK
        numeric CategoryNo PK
        numeric SubCategoryNo PK
        string Description
        string ShortName
        string Status
        numeric FinanceMajorAccNo
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ COURSE_BASE : "screen header for"
```

## 3. Entity Definitions

### 3.1 Course Base (SGMBSE)

**Purpose:** The course base master file. One record per course base / sub-base /
category / sub-category combination. This is the record the module browses and the user
selects. Staged definition: unique file, record RSGMBSE "Course Base Master File",
keyed on course base number + sub-base number + category number + sub-category number.
Read in this module with SETLL (by the in-program 4-field key built from the start
values) and forward READ.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Base Number | SGBNUM | Numeric 3,0 | PK part 1 | Shown per row (yellow); starts at 1 when blank |
| Sub-Base Number | SGBSBS | Numeric 3,0 | PK part 2 | Shown per row (white) |
| Category Number | SGBCAT | Numeric 3,0 | PK part 3 | Shown per row (blue) |
| Sub-Category Number | SGBSCT | Numeric 3,0 | PK part 4 | Shown per row (pink) |
| Course Base Description | SGBBSD | Character 40 | -- | Not shown by this module (the row shows the short name instead) |
| Course Base Short Name | SGBSNM | Character 8 | -- | The row "Base Name"; full or 8-char truncation by level (level is always 8 here, so full = 8 chars) |
| Course Base Status | SGBSTS | Character 1 | -- | Shown as stored; not used as a filter |
| Finance Major Acc No | SGBMAJ | Numeric 4,0 | -- | Shown per row |
| Created Date | SGBCDT | Numeric 8,0 | -- | YYYYMMDD; converted to DMY for display |
| Created Time | SGBCTI | Numeric 6,0 | -- | Not used by this module |
| Created By | SGBCID | Numeric 5,0 | -- | Not used by this module |
| Updated Date | SGBUDT | Numeric 8,0 | -- | YYYYMMDD; converted to DMY for display |
| Updated Time | SGBUTI | Numeric 6,0 | -- | Not used by this module |
| Updated By | SGBUID | Numeric 5,0 | -- | Not used by this module |

### 3.2 System Control (MENUCTL)

**Purpose:** Provides the centred system name (header) and screen title (footer).
Accessed as a single control record (chain on key 1), opened once and closed at the
start of the program.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line (row 21) |

## 4. Relationship Descriptions

There are **no data relationships in this module**. SGMBSE is a standalone master
file with no fields that reference another table, and the module performs no chains
between files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Screen | System Control | (screen) -> MENUCTL | n/a (screen header) | Confirmed | Screen header/footer text, read once at program start. |

The 4-level key (base / sub-base / category / sub-category) expresses the
**intra-record hierarchy** of the classification: a record with a zero in a lower-level
key field represents a classification at the higher level (which is how the row
colouring distinguishes the level). No separate parent/child tables exist for the
hierarchy levels.

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single-file module | The module reads only SGMBSE (plus MENUCTL for titles); there are no cross-file lookups, so the per-row decoration is trivial compared with the other enquiry modules. |
| Intra-record hierarchy | The base / sub-base / category / sub-category levels are encoded as the 4-level key of one record; a zero in a lower key field means "not present at that level". |
| Picker contract | The program's output is the selected record's key values (plus an unused description parameter); no other data leaves the module. |
| Read-only module | No inserts, updates, or deletes; the only row write is clearing an invalid selection mark. |
| Dates converted at runtime | Stored dates are YYYYMMDD numerics; DAT507 converts to DMY for display. |

## 6. Known Gaps and Migration Notes

- The menu definition is not staged; the menu option number, title text and any
  menu-level access control are Unable to determine from source code.
- The status field (SGBSTS) is displayed but not filtered on; valid status values and
  their business meaning are Unable to determine from source code.
- The description output parameter (IDESC) is never populated; whether callers that use
  it were expected to receive a value is Unable to determine from source code.
- The course base description (SGBBSD, 40 chars) is available on the record but not
  shown by this screen; the 8-character short name is shown instead.

## Diagram File Index

| Figure | File | Description |
|---|---|---|
| fig4 | `diagrams/fig4_erd.jpg` | Entity Relationship Diagram (to be rendered separately) |

## Version History

| Version | Date | Notes |
|---|---|---|
| 1.0 | December 2026 | Initial ERD generated from staged source (Business View v2 prompt) |
| 2.0 | December 2026 | Business View v2: UPPER_SNAKE business-term entity, staged physical layout for SGMBSE, relationship table (single-file module) |
