# Course Unit Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Course Unit Enquiry (SGM551CL / SGM551)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SGMCCU, SGMCCA, SGMCCT, SCHUSR, MENUCTL (definitions not staged); views SGMCCUL1, SGMCCUL2, SGMCCTJ1 (definitions not staged)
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
| Course Unit Master | SGMCCU | Unit number (as chained in SGM551 detail routine) | The listed/selected data: one line per course unit record |
| Course Unit Short-Name View | SGMCCUL1 (logical over SGMCCU) | Unit short name (search key 1) | List positioning for the default key |
| Course Unit Course-Number View | SGMCCUL2 (logical over SGMCCU) | Course number (search key 4) | List positioning for key 4 |
| Course Unit By Course View | SGMCCTJ1 (logical, unit view over course data) | Course short name (search key 3) | List positioning for key 3 |
| Course Unit Additional Information | SGMCCA | Unit number (as chained in the design) | Age from/to, lessons per month (population code currently disabled) |
| Course Master | SGMCCT | Course number (as chained in the detail routine) | Course description on the detail screen |
| School User Master | SCHUSR | User id (as chained in the detail routine) | Creating/updating user names on the detail screen |
| Menu Control | MENUCTL | Menu control key (as used by CHAIN in SGM551) | Menu title shown in the screen header |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). Attribute names are business terms; the physical file
> names appear only in the metadata block, the overview table, and the definition
> headings.

---

### Figure 4 -- Course Units, Their Course, Additional Info and Users

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_UNIT_MASTER {
        numeric UnitNumber "identity of the course unit"
        string UnitShortName "search key 1"
        string UnitDescription "description shown on list and detail"
        numeric Level "unit level"
        string UnitType "class type code"
        numeric CourseNumber "points at the course master"
        string CourseShortName "course of this unit"
        numeric ClassSizeMin "minimum class size"
        numeric ClassSizeMax "maximum class size"
        string CertificateType "certificate type code"
        numeric NextUnitNumber "link to the following unit"
        numeric UpdatedDateId "audit - update"
        numeric CreatedDateId "audit - create"
    }
    COURSE_UNIT_ADDITIONAL_INFO {
        numeric UnitNumber "same unit as the master record"
        numeric AgeFrom "age range lower bound"
        numeric AgeTo "age range upper bound"
        numeric LessonsPerMonth "lesson frequency"
    }
    COURSE_MASTER {
        numeric CourseNumber "identity of the course"
        string CourseShortName "search key 3"
        string CourseDescription "description on the detail screen"
    }
    SCHOOL_USER {
        numeric UserId "identity of the user"
        string UserName "displayed on the detail screen"
    }
    MENU_CONTROL {
        string MenuTitle "menu name printed in the screen header"
    }
    COURSE_MASTER ||--o{ COURSE_UNIT_MASTER : "contains units of"
    COURSE_UNIT_MASTER ||--o| COURSE_UNIT_ADDITIONAL_INFO : "has additional info for"
    COURSE_UNIT_MASTER ||--o| COURSE_UNIT_MASTER : "next unit link"
    SCHOOL_USER ||--o{ COURSE_UNIT_MASTER : "creates and updates"
```

> **Rendering note:** the additional-info and next-unit lines reflect the SGMCCA chain
> (design, population code currently commented out) and the SGUNCU self-chain in the
> detail routine of SGM551. The school user line reflects the two SCHUSR chains that
> resolve the creating and updating user names. The Menu Control entity is shown for
> completeness of the module's file usage; it has no relationship to the unit data.

---

## 3. Entity Definitions

### 3.1 Course Unit Master (SGMCCU)

**Purpose:** The master record for each course unit. SGM551 lists its records through
the three unit views (keyed by unit short name, unit number, or course number), and the
(unreachable) detail routine chains it directly on the unit number.

> **Gap:** the SGMCCU DDS is not staged. Types below are inferred from the program and
> display definitions; exact lengths are Unable to determine from source code.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Unit number | SGUNUM | Numeric (6,0) | Identity; also used to return the selected unit in the design |
| Unit short name | SGUSNM | Character (8) | Search key 1; shown on list and detail |
| Unit description | SGUDSC | Character | Shown on list (design) and detail |
| Level | SGULVL | Numeric (2,0) | Unit level |
| Unit type | SGUTYP | Character (1) | Class type code; translated via TBLF04 on the detail screen |
| Course short name | SGCSNM | Character (8) | The course the unit belongs to |
| Course number | SGCNUM | Numeric (6,0) | Join to the course master; search key 4 via SGMCCUL2 |
| Class size minimum | SGUMIN | Numeric (3,0) | Detail screen |
| Class size maximum | SGUMAX | Numeric (3,0) | Detail screen |
| Certificate type | SGUCTY | Character (1) | Detail screen; translated via TBLF04 |
| Next unit number | SGUNCU | Numeric (6,0) | Self-link to the following unit on the sequence |
| Update date/time/id | SGUCDT / SGUCTI / SGUCID | Date / Time / Numeric (5,0) | Audit trail (update); resolved via DAT507 and SCHUSR |
| Create date/time/id | SGUUDT / SGUUTI / SGUUID | Date / Time / Numeric (5,0) | Audit trail (create); resolved via DAT507 and SCHUSR |

### 3.2 Course Unit Views (SGMCCUL1, SGMCCUL2, SGMCCTJ1)

**Purpose:** Logical views that let SGM551 position the list on each search key:
SGMCCUL1 on the unit short name, SGMCCUL2 on the course number, SGMCCTJ1 on the course
short name (carrying unit view fields for the key-3 listing). SGM551 also declares
renamed copies of SGMCCU fields over SGMCCUL1 and SGMCCUL2 (KRENAME) so the same record
variables serve all three unit views.

> **Gap:** none of the three view definitions is staged; key composition is inferred
> from the SETLL/READ usage in SGM551.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| (view fields) | Same as SGMCCU | -- | See Course Unit Master above |

### 3.3 Course Unit Additional Information (SGMCCA)

**Purpose:** Companion record per course unit holding the age range and lesson
frequency. In the design it is chained on the unit number to fill the age-from /
age-to / lessons-per-month list columns; the population code is commented out in the
current source.

> **Gap:** the SGMCCA DDS is not staged; only the three fields used by SGM551 are
> confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Age from | SGAAFR | Numeric (4,2) | Age range lower bound |
| Age to | SGAATO | Numeric (4,2) | Age range upper bound |
| Lessons per month | SGALE# | Numeric (2,0) | Lesson frequency |

### 3.4 Course Master (SGMCCT)

**Purpose:** Course records. Used by SGM551 only in the detail routine: chained on the
unit's course number to fetch the course description (and, in the design, the course
short name).

> **Gap:** the SGMCCT DDS is not staged; only the two fields used by SGM551 are
> confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| Course number | SGCNUM | Numeric (6,0) | Key (as chained by SGM551) |
| Course short name | SGCSNM | Character (8) | Shown on the detail screen |
| Course description | SGCDSC | Character (35) | Shown on the detail screen |

### 3.5 School User Master (SCHUSR)

**Purpose:** User records. Chained in the detail routine on the unit's creating and
updating user ids to resolve the displayed user names; a miss blanks the name.

> **Gap:** the SCHUSR DDS is not staged; only the user id and user name fields used by
> SGM551 are confirmable.

| Business Field Name | Physical Field | Type | Business meaning |
|---|---|---|---|
| User id | (key, as chained by SGM551) | Numeric (5,0) | Identifies the creating/updating user |
| User name | SCHNAM | Character (30) | Displayed on the detail screen |

### 3.6 Menu Control (MENUCTL)

**Purpose:** Shared menu/session control record. SGM551 opens, chains, and closes it
purely to obtain the menu title for the screen header.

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
| R-001 | Course Master | Course Unit Master | SGMCCT <- SGMCCU | One course to many units (inferred) | Confirmed as an application join | Each unit carries the course number/short name; the detail routine chains SGMCCT on it. |
| R-002 | Course Unit Master | Course Unit Additional Info | SGMCCU <- SGMCCA | One unit to at most one addl info | Confirmed (design) | The design chains SGMCCA on the unit number; population code currently commented out. |
| R-003 | Course Unit Master | Course Unit Master (next) | SGMCCU (self) | One unit to at most one next unit | Confirmed (design) | The detail routine chains SGMCCU on the unit's next-unit number to show the following unit. |
| R-004 | School User Master | Course Unit Master | SCHUSR <- SGMCCU | One user to many units (created/updated) | Confirmed (design) | Two SCHUSR chains resolve the creating and updating user names on the detail screen. |
| R-005 | Menu Control | (none) | MENUCTL | Independent | Confirmed | Read once at start-up for the header title. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| View-per-search-key pattern | Three logical views (plus the master keyed on unit number) exist so the list can be positioned on any of the four documented search keys without rewriting the record format (KRENAME aliases). |
| Detail-screen enrichment | The detail routine is the only place that touches SGMCCA, SGMCCT, TBLF04, DAT507 and SCHUSR; the list screen touches only the unit views. The routine is currently unreachable (selection block commented out). |
| Audit trail by id | Creating/updating users are stored as ids and resolved to names at display time; a missing user blanks the name. |
| Read-only module | No write, update, or delete operations exist in SGM551. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SGMCCU, SGMCCA, SGMCCT, SCHUSR, MENUCTL and the three views have no staged DDS. | Field details beyond program usage must be recovered from the live system before migration. |
| Disabled relationships | R-002 and the detail-screen lookups (R-003, R-004) are implemented but unreachable in the current source. | Migration must decide whether to restore or drop the detail function. |
| No database integrity | Unit-to-course, next-unit, and user links are procedural; missing targets blank display fields. | Data-quality risk if codes are renamed or deleted. |
| No authorisation | No SGM580 or user check anywhere in the module. | Migration should add the standard School User gate. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Course units, course master, additional info, school users (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD for SGM551 (Course Unit Enquiry, S572) |

---

*End of SGM551 ERD -- Business View v2.0*
*Confirmed from local staged sources: SGM551CL.clp, SGM551.rpg, SGM551FM.dspf*
*Document standard: Business View v2 | December 2026*
