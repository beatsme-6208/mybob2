# Examination Master Listing
## Entity Relationship Diagram (Business View)

> **Module:** Examination Master Listing (SXM506; no CLP -- menu calls the RPG directly)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SGMEXM, SCHUSR, SGMBSE, MENUCTL; printer file SXM506RPO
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

---

## 1. Entity Overview

The program reads four database files and writes one printer file. The examination
master is the central entity: it is read sequentially, record by record, and each
record produces one detail line of the listing. Two reference lookups hang off each
examination record -- the school user (for the update name, via the record's user id)
and the course base (via the record's base number with zeroed sub-parts). The system
control file is read once at start-up; its record is not visibly used.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Master | SGMEXM | SCSRC | -- (sequential read; key fields not provable from usage) | Central -- source of every detail line; supplies user id, update date, base number |
| School User | SCHUSR | SCSRC | User id (inferred -- chain factor is the examination's user id) | Update-name source; lookup result used with apparently inverted branches (see BR-004) |
| Course Base | SGMBSE | SCSRC | Base number + sub-base + category + sub-category (key list, inferred) | Reference lookup; result not visibly used and miss indicator never tested |
| System Control | MENUCTL | CTLSRC | Chain key 1 (literal) | Read once at start-up; record not visibly used -- probable template residue |
| Examination Master Listing report | SXM506RPO (printer) | -- | -- | Output -- header, detail, footer record writes; PRTF definition not staged |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Physical file names appear only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Core Structure: Examination Master with School User, Course Base, and Report Output

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_MASTER {
        string ExamUserid
        date ExamUpdateDateYMD
        numeric BaseNumber
    }
    SCHOOL_USER {
        string Userid PK
        string SchoolName
    }
    COURSE_BASE {
        numeric BaseNumber PK
        numeric SubBase PK
        numeric Category PK
        numeric SubCategory PK
    }
    SYSTEM_CONTROL {
        numeric ControlKey
    }
    EXAM_MASTER_LISTING_REPORT {
        string HeaderLines
        string DetailLines
        string FooterLines
    }
    EXAM_MASTER }o--|| SCHOOL_USER : "user id resolves to school user"
    EXAM_MASTER }o--|| COURSE_BASE : "base number with zeroed sub-parts resolves to base"
    EXAM_MASTER ||--o{ EXAM_MASTER_LISTING_REPORT : "each record prints one detail line"
    SYSTEM_CONTROL ||--o{ EXAM_MASTER_LISTING_REPORT : "read at start-up, record not visibly used"
```

> **Rendering note:** all relationships are application-level reads inside SXM506;
> their join keys are inferred from RPG chain/read usage because the file definitions
> and the printer file definition are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

### 3.1 Examination Master (SGMEXM)

**Purpose:** Register of examinations. Read sequentially (whole file, from the first
record to end of file); every record produces one printed detail line. No record is
filtered.

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from
> SXM506.rpg usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam User Id | SXMUID | Character (inferred) | -- | Chain factor to the school user file for the update-name lookup |
| Exam Update Date | SXMUDT | Numeric 8,0 (inferred, YMD) | -- | Converted to DMY by DAT507 for printing |
| Base Number | SGBNUM | Numeric (inferred) | -- | First part of the course base key list |
| (other fields) | -- | -- | -- | Unable to determine from source code -- the detail line content lives in the unstaged printer file |

### 3.2 School User (SCHUSR)

**Purpose:** Register of school users. Looked up per examination record by the user id
stored on the examination record, to supply the update name.

> **Gap:** the SCHUSR file source is not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key, inferred) | Character (inferred) | PK (inferred) | Matched against the examination record's user id |
| School Name | SCHNAM | Character (inferred) | -- | As coded: moved into the update-name field only when the lookup FAILS (stale/blank area); the lookup-hit branch blanks the update name -- apparently inverted, see BR-004 |

### 3.3 Course Base (SGMBSE)

**Purpose:** Base master. Looked up per examination record with a four-part key built
from the examination's base number and three zeroed parts. The lookup result is not
visibly used and the found indicator is never tested.

> **Gap:** the SGMBSE file source is not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | SGBNUM | Numeric (inferred) | Key part 1 | Taken from the current examination record |
| Sub Base | SUBBSE | Numeric 3,0 (provable -- zeroed by the program) | Key part 2 | Forced to zero |
| Category | CAT | Numeric 3,0 (provable -- zeroed by the program) | Key part 3 | Forced to zero |
| Sub Category | SUBCAT | Numeric 3,0 (provable -- zeroed by the program) | Key part 4 | Forced to zero |

### 3.4 System Control (MENUCTL)

**Purpose:** Shared control file. Opened, chained on key value 1, and closed during
initialisation. The found indicator is never tested and no field of the record is
moved by any visible operation. Sibling interactive programs use this file for screen
header/footer text; here the read appears to be template residue.
Source: shared control file, Available (CTLSRC). Full field usage in this module:
Unable to determine from source code.

### 3.5 Examination Master Listing Report (SXM506RPO, printer)

**Purpose:** Spooled output of the listing. The program declares the file as an
externally described printer file and writes three record types: a header (at start
and on every overflow), one detail line per examination record, and a single footer at
end of run. The PRTF member is not staged, so the record format names, column layout,
and the program fields feeding each column: Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Master | School User | SGMEXM -> SCHUSR | Many-to-one, read-only | Confirmed (usage) | Chain on the examination's user id. As coded, the name is taken on a MISS (stale/blank area) and blanked on a HIT -- apparently inverted; intent: Unable to determine from source code. |
| R-002 | Examination Master | Course Base | SGMEXM -> SGMBSE | Many-to-one, read-only | Confirmed (usage) | Chain on base number + zeroed sub-base/category/sub-category. Result not visibly used; miss indicator never tested. |
| R-003 | Examination Master | Examination Master Listing Report | (sequential read) -> SXM506RPO | One-to-many control flow | Confirmed | Each examination record read produces one detail line between header and footer. |
| R-004 | System Control | Examination Master Listing Report | MENUCTL -> (none visible) | Read-only, no visible effect | Confirmed (usage) | Record chained at start-up; no field is moved; probable template residue. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Whole-file listing | No selection, no parameters, no screen: every run prints every examination record in physical order. |
| Update-name inversion | The found/not-found branches of the school user lookup appear swapped relative to the obvious intent (see R-001). Flagged as the top defect candidate. |
| Dead lookups | The course base chain, the system control read, the DATE10 system-date fetch, and the signed-on user id read have no visible effect on the output. |
| Pagination | Manual header re-issue at a line counter above 50; the final overflow check can print one redundant header before the footer when the last partial page holds exactly 51 lines. |
| Read-only | No database file is written; the only output is the spooled listing. |
| No batch submission | The program prints inside the job the menu starts; there is no SBMJOB, no job queue reference, no batch engine. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMEXM, SCHUSR, SGMBSE, MENUCTL layouts are absent; keys/fields are inferred from RPG usage. | Migration risk -- recover or rebuild from the live system |
| Printer file not staged | SXM506RPO PRTF member absent; printed layout undocumented. | Report fidelity requires live spool comparison |
| Update-name inversion unresolved | R-001 branches appear swapped; intent not provable from source. | Possible systematic data-quality defect in the printed name column |
| No database-level referential integrity | R-001..R-004 are application-enforced. | Data integrity risk |
| Entry CLP not staged | No CLP member in the module folder; the calling menu is not staged. | Menu-level control: Unable to determine from source code |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Examination Master, School User, Course Base, System Control, report output (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM506 (module S719) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM506 ERD -- Business View v2.0, module S719.*