# Active Student By Sch/Base/Course
## Entity Relationship Diagram (Business View)

> **Module:** Active Student By Sch/Base/Course (SST912CL / SST912 / SST913JQ / SST914 (not staged) / SST913)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SST912FM, SENENR, TBLSTR, SGMBSE, SGMCCTL1, SCHUCT, SCHCPD, WRKDLC, MENUCTL, MENUPRF, SST913RP, SST913R2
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

The panel program (SST912) validates the report Year/Month and the run-at
date/time and returns them to the CL wrapper. The batch job (SST913JQ) opens
the enrolment inventory file through a query view restricted to the requested
month (active status, non-negative counts) sorted by base, course, level,
type and school, allocates a working school list member and populates it via
SST914 (not staged), overrides the two printer files, and calls the report
program (SST913). SST913 accumulates the per-record count measure per course
for each school on the working list, applying the user's base-access
restriction, and prints course detail rows with per-school columns, base
breaks, base subtotals and a grand total.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Enrolment Inventory | SENENR | SCSRC | (query-view selection on enrolment year-month) | Source records: month, status, base, course, level, type, school, counts |
| School Master | TBLSTR | SCSRC | School number (inferred) | School short name (header builder, currently not called) |
| Base Master | SGMBSE | SCSRC | Base number (inferred) | Base description on base breaks |
| Course Master | SGMCCTL1 | SCSRC | Course number (inferred) | Course description on detail rows |
| School User Control | SCHUCT | SCSRC | User number (inferred) | Base-restriction gate (subscription level A/S) |
| Base Access | SCHCPD | SCSRC | User number + base number (inferred) | Per-base record filter for restricted users |
| Working School List | WRKDLC | SCSRC (working) | School number | Per-request list of schools in the report (populated by SST914) |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Centre text; run-queue resolution (queue ref 8228) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |
| Report Output (main) | SST913RP | SCSRC (printer) | -- | Printer file, columns 1-16 |
| Report Output (extended) | SST913R2 | SCSRC (printer) | -- | Printer file, columns 17-32 |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Physical file names appear only
> in the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

### Figure 4 -- Core Structure: Enrolment Inventory, Masters, Authorisation, and Working Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    ENROLMENT_INVENTORY {
        numeric EnrolmentYearMonth
        string Status
        string AgeAgencyCode
        numeric BaseNumber
        string CourseNumber
        numeric Level
        numeric Type
        numeric SchoolNumber
        numeric ClassCount
        numeric CourseCount
    }
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolShortName
    }
    BASE_MASTER {
        numeric BaseNumber PK
        string BaseDescription
    }
    COURSE_MASTER {
        string CourseNumber PK
        string CourseDescription
    }
    SCHOOL_USER_CONTROL {
        numeric UserNumber PK
        string SubscriptionLevel
    }
    BASE_ACCESS {
        numeric UserNumber
        numeric BaseNumber
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    REPORT_OUTPUT_MAIN {
        string CourseCode
        string CourseDescription
        string SchoolColumns
        numeric RowTotal
    }
    ENROLMENT_INVENTORY }o--|| SCHOOL_MASTER : "record school"
    ENROLMENT_INVENTORY }o--|| BASE_MASTER : "record base"
    ENROLMENT_INVENTORY }o--|| COURSE_MASTER : "record course"
    BASE_ACCESS }o--|| BASE_MASTER : "user base access"
    SCHOOL_USER_CONTROL ||--o{ BASE_ACCESS : "user holds base access"
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_SCHOOL_LIST }o--|| ENROLMENT_INVENTORY : "filters records"
    ENROLMENT_INVENTORY ||--o{ REPORT_OUTPUT_MAIN : "accumulated into"
```

> **Rendering note:** relationships are application-level reads inside SST913
> (report program); join keys are inferred from RPG chain/read usage because
> the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the
staged sources.

### 3.1 Enrolment Inventory (SENENR)

**Purpose:** The enrolment inventory records; the report source. Opened by the
batch job through a query view that keeps only records for the requested
year-month with active status, a blank age/agency code and non-negative class
and course counts, sorted by base, course, level, type and school.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Enrolment Year/Month | SFEYMN (inferred) | Numeric 6 (inferred) | Query filter | *EQ the requested YYYYMM |
| Enrolment Status | SFESTS (inferred) | Character (inferred) | Query filter | *EQ ACT (active) |
| Age/Agency Code | SFEAGC (inferred) | Character (inferred) | Query filter | *EQ blank |
| Class Count | SFESCN (inferred) | Numeric (inferred) | Query filter + measure | *GE 0; the count summed into the report columns |
| Course Count | SFECCN (inferred) | Numeric (inferred) | Query filter | *GE 0 |
| Base Number | SFEBSE (inferred) | Numeric (inferred) | Sort key 1 | Grouped into base breaks |
| Course Number | SFECSN (inferred) | Character (inferred) | Sort key 2 | Grouped into course detail rows |
| Level / Type | SFELVL / SFETYP (inferred) | Numeric (inferred) | Sort keys 3-4 | Sorting only |
| School Number | SFELID (inferred) | Numeric (inferred) | Sort key 5 | Filtered against the working school list |

### 3.2 School Master (TBLSTR)

**Purpose:** Register of schools. The (currently not called) header builder
chains it for the school short names of the report header.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric (inferred) | PK (inferred) | Chained from the working school list (PRTSCH) |
| School Short Name | STSHRT (inferred) | Character 8 (inferred) | -- | Printed in the header column titles |

### 3.3 Base Master (SGMBSE)

**Purpose:** Register of bases; the report chains it on base change to print
the base description on the base break.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Base Number | (inferred) | Numeric 3 (inferred) | PK (inferred) | Chain key from the record's base |
| Base Description | SGBBSD (inferred) | Character 40 (inferred) | -- | Printed on the base break line |

### 3.4 Course Master (SGMCCTL1)

**Purpose:** Courses addressed by course number; the report chains it on
course change to print the course description on the detail row.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Course Number | (inferred) | Character (inferred) | PK (inferred) | Chain key from the record's course |
| Course Description | SGCDSC (inferred) | Character (inferred) | -- | Printed on the course detail row |

### 3.5 School User Control (SCHUCT) and Base Access (SCHCPD)

**Purpose:** SCHUCT lists users subject to the base-restriction gate and
carries the subscription level (A or S). SCHCPD holds per-user base access;
for restricted users (not on SCHUCT, subscription level other than A) a record
is counted only when a base access record exists for the user and the
record's base.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Number | (inferred) | Numeric 5 (inferred) | PK (inferred) | Menu user number (MENUPRF) |
| Subscription Level | (inferred, SUSBSL) | Character 1 (inferred) | -- | A = no restriction; otherwise restricted |
| Base Number | (inferred) | Numeric (inferred) | Key part 2 (SCHCPD) | The record's base |

### 3.6 Working School List (WRKDLC)

**Purpose:** Per-request working-file member carrying the list of schools
included in the report. Allocated by the batch job (MBRGET/ADDMBR/OVRDBF) and
populated by SST914 (not staged); the report program chains each record's
school against it and counts only matching schools.

> **Gap:** file source not staged; population logic not staged (SST914).

### 3.7 System Control (MENUCTL) and Menu Preference (MENUPRF)

**Purpose:** MENUCTL provides the centre text and the run-queue reference
(8228). MENUPRF maps the user id to the menu user number used by the
authorisation checks in the report program.

> **Gap:** MENUPRF source not staged.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Centre Text | CTLCTR (inferred) | Character 40 | Report header line 1 |
| Run Queue Reference | (queue reference 8228) | -- | Batch job run queue resolved via MENU16 |
| Menu User Number | (inferred, MENUSR) | Numeric/char 50 (inferred) | Authorisation key (SCHUCT/SCHCPD) |

### 3.8 Report Output (SST913RP and SST913R2)

**Purpose:** The two printer files of the report. SST913RP carries the main
layout (header, course header with school columns 1-16, base break, detail,
base subtotal, grand total). SST913R2 (added 16/10/2020) carries the extended
school columns 17-32 with matching header/break/detail/subtotal/total
formats, printed when more than 16 schools are involved.

Staged formats (from the printer file sources): HDR (title, user, date, time,
period, page), HDR2 (course columns 1-16 header), BRK01 (BASE: number and
description); HDR21/HDR22/BRK21 on SST913R2. The remaining record formats
(DET01, SUM01, SUM02 and the _2x variants) are defined in the program's
O-spec, which is missing from the staged copy.

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential
integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Enrolment Inventory | School Master | SENENR -> TBLSTR | Many-to-one, read-only | Confirmed | Records carry the school; used for the working-list filter and (currently not called) the header short names. |
| R-002 | Enrolment Inventory | Base Master | SENENR -> SGMBSE | Many-to-one, read-only | Confirmed | Base change triggers a break with the base description. |
| R-003 | Enrolment Inventory | Course Master | SENENR -> SGMCCTL1 | Many-to-one, read-only | Confirmed | Course change triggers the detail row with the course description. |
| R-004 | Base Access | Base Master | SCHCPD -> SGMBSE | Many-to-one, read-only | Confirmed | Restricts counted records for users without full subscription. |
| R-005 | School User Control | Base Access | SCHUCT -> SCHCPD | One-to-many, read-only | Confirmed | The user's subscription level decides whether the base filter applies. |
| R-006 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, control flow | Confirmed | Populated by SST914 (not staged); iterated as the report's school passes. |
| R-007 | Working School List | Enrolment Inventory | WRKDLC -> SENENR | Control flow (filter) | Confirmed | Records whose school is not on the list are excluded. |
| R-008 | Enrolment Inventory | Report Output | SENENR -> SST913RP/R2 | Aggregation | Confirmed | Per-record counts accumulate into course detail rows, base subtotals and the grand total. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single report, no selection screen options | The only parameter is the report Year/Month (plus run-at date/time); schools are determined by the batch stage, not the user. |
| Query view as the selection mechanism | The month/status/count filter is enforced with OPNQRYF on SENENR; the same view is re-opened twice (before and after the school-list population). |
| Selection via working member | The working school list is a per-request member allocated by the batch job itself (the CL wrapper allocates nothing). |
| Two-pass per-school accumulation | The view is re-read once per school; each pass adds only that school's records to its column. |
| Fixed 32-school layout | Up to 16 school columns per page on the main printer file; schools 17-32 on the extended printer file (added 16/10/2020). |
| Printer override | Both printer files are overridden to 240 lines / CPI 15 before printing (03/02/2012 change). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SST914 not staged | School-list population logic absent. | Report scope (which schools) cannot be documented or tested |
| Staged SST913.RPG truncated | File ends at the O-spec header; output record formats missing. | Printed layout per record only partially verifiable |
| PRTSCH not called | School header builder commented out of the active path. | Header school names may be blank; needs verification |
| SENENR definition not staged | Filter fields and counted measure rest on field names/usage. | Migration risk -- recover the file definition |
| DAT509 not staged | Month-name utility for the period line absent. | Minor migration gap |
| No database-level referential integrity | R-001..R-008 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: enrolment inventory, masters, authorisation, working files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST912 (module S544) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SST912 ERD -- Business View v2.0, module S544.*
