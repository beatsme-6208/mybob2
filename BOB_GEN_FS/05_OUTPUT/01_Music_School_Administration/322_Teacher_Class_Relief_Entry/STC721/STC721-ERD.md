# Teacher Class Relief Entry
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Class Relief Entry (STC721CL / STC721)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

Two database files are accessed by the STC721 module itself, both read-only. The central
entity is the **Teacher Leave Application** (STCAPL) -- the batch being validated before
the relief entry handover.

| Entity (Business Name) | Physical File | Key (as far as determined) | Role in this module |
|---|---|---|---|
| Teacher Leave Application | STCAPL | Application Number (chained as used) | Existence check and void (status V) guard |
| System Control | MENUCTL | Positional (chain on 1; no key field defined) | Screen header (centred system name) and footer title |

> **Scope note:** The relief entry process that this module hands over to (STC722) and
> the search popup (STC720) work against additional entities (class relief records,
> teacher master, and others) that are not accessed by STC721 itself and whose programs
> were not found in the staged sources. They are outside the entity boundary of this
> document.

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names only. The
> physical file names appear in the Entity Overview table and the Entity Definitions
> headings, not in the diagram.

---

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LEAVE_APPLICATION {
        numeric ApplicationNumber PK
        numeric TeacherNumber
        string LeaveType
        numeric LeaveStartDate
        numeric LeaveEndDate
        numeric StartTime
        numeric TotalHours
        string Status
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SYSTEM_CONTROL ||--o{ LEAVE_APPLICATION : "screen header on application screens"
```

**Figure 4:** The leave application is the single business entity validated by this
module; the system control record supplies the screen presentation text.

---

## 3. Entity Definitions

Field tables below are based on the fields actually referenced by STC721 (RPG and DSPF)
plus staged physical file sources where available. Fields of files whose source was not
staged are marked where the full definition is unknown.

---

### 3.1 Teacher Leave Application (STCAPL)

**Purpose:** One record per teacher leave application. This module validates that the
entered application number exists and that the application has not been voided.
Source: physical file source NOT staged -- fields documented from STC721.RPG usage and
from sibling modules' usage of the same file (STC823 reads the same file).

| Business Field Name | Type (as used) | Business meaning |
|---|---|---|
| Application Number | Numeric 8,0 (shown Z-edited) | Unique number of the leave application; the chain key used by this module |
| Application Status | Character 1 (compared to 'V') | Life-cycle status; V = voided (business meaning of the other codes Unable to determine from source code) |
| Teacher Number | Numeric 5,0 | The applying teacher (not displayed by this module) |
| Leave Type | Character 2 | Leave type code (not displayed by this module) |
| Leave Start Date / Leave End Date | Numeric 8,0 each | Leave period, year-month-day (not displayed by this module) |
| Start Time | Numeric 4,0 | Lesson start time (not displayed by this module) |
| Total Hours | Numeric 5,2 | Total hours of the leave (not displayed by this module) |

Full key structure and remaining fields: Unable to determine from source code (physical
file not staged).

---

### 3.2 System Control (MENUCTL)

**Purpose:** Provides the centred system name and footer title text shown on the screen.
Read-only; accessed positionally (chain on 1 -- no key field defined).
Source: staged physical file `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUCTL.pf`.

| Business Field Name | Description |
|---|---|
| System Name (Centred) | Centred system name shown at row 1 of the screen |
| Screen Title (Footer) | Footer title line shown at row 21 of the screen |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher Leave Application | (downstream relief entry) | STCAPL -> (STC722 working set) | Handover, not a stored link | Confirmed from usage | The validated application number is passed to the relief entry program STC722, which creates or updates the class relief records for the application. The relief records themselves are outside this module's file access (STC722 source not staged). |
| R-002 | System Control | Teacher Leave Application | MENUCTL -> (screen) | Many-to-one, read-only | Confirmed from usage | The screen displays the centred system name and footer title from the system control record. No writes are performed. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only gateway | STC721 opens every file it touches without update capability. The business data boundary of the module is the STC722 call. |
| Status-driven guard | The only application attribute inspected is the status code (V = voided). The module has no knowledge of the rest of the application's life cycle. |
| Single-key access | The application is always accessed by its application number (chain); no secondary indexes or browse paths are used. |
| Dates are plain numerics | The screen date is an 8-digit value produced by the shared date utilities; no application dates are displayed by this module. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| STCAPL physical file not staged | The leave application file definition (full field list, key structure) is not in the staging area; only fields referenced by the module are documented. | Migration analysis incomplete for this file |
| Status code catalogue unknown | Only status 'V' (voided) is evidenced in this module's source. The full application status set and its transitions are not documented here. | State model cannot be fully specified without further sources |
| STC722 and STC720 not found | The handover target (relief entry) and the search popup were not found in the staged BIBASSRC sources; the entities they work against are not documented in this batch. | Data-flow across the module boundary is undocumented |
| No database-level integrity | The existence/void guard is application-enforced only. | Direct database operations can bypass the guard |

---

## Diagram File Index

The following diagram file is referenced in Section 2. It is to be rendered separately and
saved in the `diagrams\` folder alongside this document.

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 | Entity relationship diagram (business-term entity names) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD in Business View v2 -- Mermaid entity names are UPPER_SNAKE business terms only; physical file names appear in metadata, Entity Overview, and Entity Definitions headings only |

---

*End of STC721 ERD -- Business View v2.0*
*Field usage confirmed from local reads of:*
*01_SOURCE_FILE\STC721_Teacher_Class_Relief_Entry\STC721.RPG and STC721FM.DSPF*
*Staged physical file: SGM534...\MENUCTL.pf*
*STCAPL physical file source: not staged -- fields documented from program usage only*
