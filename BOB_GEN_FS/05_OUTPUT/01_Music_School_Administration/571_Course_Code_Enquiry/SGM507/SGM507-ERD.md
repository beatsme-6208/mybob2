# Course Code Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Course Code Enquiry (SGM507CL / SGM507)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMCCTL1, SGMBSE, MENUCTL (definitions not staged)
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Course Master | SGMCCTL1 | Course short name (as used by SETLL/CHAIN in SGM507) | The listed data: one line per active course record |
| Course Base | SGMBSE | Base number + category + sub-category (0/0/0 used here) | Base short name enrichment per listed course |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM507) | Menu title shown in the screen header |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms; the physical file
> names appear only in the metadata block, the overview table, and the definition
> headings.

---

### Figure 4 -- Course Master, Course Base and Menu Control

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER {
        string CourseShortName "key of the course master"
        numeric CourseNumber "course number"
        string CourseDescription "free text description"
        string CourseStatus "must be A active to be listed"
        numeric BaseNumber "points at the course base"
        numeric Level "course level"
        string CourseType "two character type code"
        string ProductType "one character product type"
        numeric FeeTerm "fee term code"
        string RegistrationFlag "one character flag"
        numeric Royalty "royalty value"
    }
    COURSE_BASE {
        numeric BaseNumber "base number"
        string BaseShortName "base short name shown on the list"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
    }
    COURSE_BASE ||--o{ COURSE_MASTER : "supplies base short name to"
```

> **Rendering note:** the base-to-course line reflects the per-line CHAIN of SGMBSE by
> (base number, 0, 0, 0) in SGM507. The Menu Control entity has no relationship to the
> course data; it is shown for completeness of the module's file usage.

---

## 3. Entity Definitions

### 3.1 Course Master (SGMCCTL1)

**Purpose:** The master record for each course code. SGM507 positions on the short-name
key (SETLL), scans sequentially, and lists only records whose status is 'A'. The header
CHAIN on the same key shows the matched record's number and description.

> **Gap:** the SGMCCTL1 DDS is not staged. Types below are inferred from the display
> fields the program feeds; exact lengths/precisions are Unable to determine from source
> code beyond the program's field definitions.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Course short name | SGCSNM | Character (8) | Key; the code the user searches and selects |
| Course number | SGCNUM | Numeric (6,0) | Returned to the caller on selection |
| Course description | SGCDSC | Character | Shown in the list header when the search matches |
| Course status | SGCSTS | Character (1) | Only 'A' (active) records are listed |
| Base number | SGBNUM | Numeric (3,0) | Join to the course base file |
| Base category flags | SGBSBS / SGBCAT / SGBSCT | Numeric (3,0) each | Copied to the list's category columns |
| Level | SGCMLV | Numeric (2,0) | Course level |
| Course type | SGCTYP | Character (2) | Two-character type code |
| Product type | SGCPTY | Character (1) | One-character product type flag |
| Fee term | SGCFTM | Numeric (2,0) | Fee term code |
| Registration flag | SGCREG | Character (1) | Registration flag shown on the list |
| Royalty | SGCROY | Numeric (6,0) | Royalty value |

### 3.2 Course Base (SGMBSE)

**Purpose:** Base records. For each listed course, SGM507 chains this file with key
(base number, category 0, sub-category 0) and, when found, prints the base short name
on the course line; on a miss the base short name is blank.

> **Gap:** the SGMBSE DDS is not staged. Only the two fields used by SGM507 are
> confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Base number | SGBNUM | Numeric (3,0) | Key part 1 |
| Category | CAT | Numeric (3,0) | Key part 2 (zero in this module) |
| Sub-category | SCAT | Numeric (3,0) | Key part 3 (zero in this module) |
| Base short name | SGBSNM | Character (8) | Shown on the course list line |

### 3.3 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record used across modules. SGM507 opens,
chains, and closes it purely to obtain the menu title for the screen header.

> **Gap:** the MENUCTL DDS is not staged; only the menu-title field usage is
> confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Menu title | CTLCTR | Character | Printed in the top header line |
| Screen control line | CTLSCR | Character | Printed in the bottom command line |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level constraints are
provable from the staged sources.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Course Base | Course Master | SGMBSE <- SGMCCTL1 | One base to many courses (inferred) | Confirmed as an application join | Each course line chains SGMBSE by (base number, 0, 0, 0); a miss blanks the base short name. |
| R-002 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title; no link to course data. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Active-only listing | The status filter (SGCSTS = 'A') is applied in the program's page-load routine, added 22/01/13; the file itself still holds non-active records. |
| Position-then-scan access | SETLL on the short-name key positions the file; the list then reads sequentially, skipping non-active records. |
| Per-line base join | Every listed line performs its own CHAIN against SGMBSE; there is no batching or caching. |
| Read-only module | No write, update, or delete operations exist in SGM507. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMCCTL1, SGMBSE, MENUCTL DDS are absent from staging. | Field lengths/keys beyond program usage must be recovered from the live system before migration. |
| No database integrity | The base join is purely procedural; a course can reference a missing base (displayed as blank). | Data-quality risk on migration if bases are renamed. |
| No authorisation | No SGM580 or user check anywhere in the module. | Migration should add the standard School User gate. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Course master, course base, menu control (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SGM507 (Course Code Enquiry, S571) |

---

*End of SGM507 ERD -- Business View v2.0*
*Confirmed from local staged sources: SGM507CL.clp, SGM507.rpg, SGM507FM.dspf*
*Document standard: Business View v2 | December 2026*
