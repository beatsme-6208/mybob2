# Intake Rpt By StudentCls Comm.Mth
## Entity Relationship Diagram (Business View)

> **Module:** Intake Rpt By StudentCls Comm.Mth (SST965; controller SST965CL; batch chain SST966JQ / SST966 / SST968 / SST967)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SGMCLS, SSTMTM (via listing SSTMTML2), WRKDLC, WRKDPT, SST967RP / SST967R2 (printer), MENUCTL, MENUPRF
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

| Business entity | Physical file | Role in module |
|---|---|---|
| Store Master | TBLSTR | School validation (existence + SGM527 authorisation), blank-school expansion |
| Course Unit Listing | SGMCCUL1 | Course unit validation, blank-unit expansion |
| Class Master | SGMCLS | Source of the class selection (class start date SCLASD in the month span) |
| Student Movement Transaction Master | SSTMTM | Parent file; layout staged |
| Student Movement Transaction Listing | SSTMTML2 | Class-number-ordered access path used per class by the extract |
| Run Scope: Schools | WRKDLC | Per-run work member holding the selected schools |
| Run Scope: Course Units | WRKDPT | Per-run work member holding the selected course units |
| Class Intake Extract | Per-run work file (written by SST966) | Entry-type 11/12/22 student movements per in-scope class |
| Enriched Report Data | Per-run work file (written by SST968, Not found) | Read by the SST967 report |
| Printer: Report Form 1 | SST967RP | 180 lines, CPI 12 (OVRPRTF when REP1 = 'X') |
| Printer: Report Form 2 | SST967R2 | 132 lines, CPI 10 (OVRPRTF when REP2 = 'X') |
| Menu Control | MENUCTL | Screen header/footer |
| User Preference | MENUPRF | Resolving the user number |

## 2. ERD Diagrams

> **Figure -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ RUN_SCOPE_SCHOOLS : "in-scope stores"
    COURSE_UNIT_LISTING ||--o{ RUN_SCOPE_UNITS : "in-scope units"
    STORE_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    CLASS_MASTER ||--o{ STUDENT_MOVEMENT_LISTING : "class-keyed movements"
    STUDENT_MOVEMENT_LISTING ||--o{ CLASS_INTAKE_EXTRACT : "SST966 entry types 11 12 22"
    CLASS_INTAKE_EXTRACT ||--o{ ENRICHED_REPORT_DATA : "SST968 enriched"
    ENRICHED_REPORT_DATA ||--o{ PRINT_OUTPUT : "SST967 via SST967RP or SST967R2"
    RUN_SCOPE_SCHOOLS ||--o{ CLASS_INTAKE_EXTRACT : "scope filter"
    RUN_SCOPE_UNITS ||--o{ CLASS_INTAKE_EXTRACT : "scope filter"
    USER_PREFERENCE ||--|| USER_PROFILE : "user number"
    USER_PROFILE ||--o{ STORE_MASTER : "authorised stores SGM527"
```

The student movement listing (SSTMTML2) is an access path over STUDENT_MOVEMENT
(keyed by class number, student number, start date) and is drawn as a related entity
for readability.

## 3. Entity Definitions

### STORE_MASTER (TBLSTR)
Fields used: STRNUM (store number, key), STRNAM (store name), and the fields consumed
by the multi-selection path. The full layout is staged; only the fields referenced by
this module are listed.

### COURSE_UNIT_LISTING (SGMCCUL1)
Fields used: course unit code (key) and identity fields consumed by the panel and
batch steps. Fields not referenced by the staged RPG: Unable to determine from
source code.

### CLASS_MASTER (SGMCLS)
Fields evidenced by usage: class number (SCLNUM, key), class start date (SCLASD),
plus the course/unit fields chained by the extract. DDS not staged; other fields:
Unable to determine from source code.

### STUDENT_MOVEMENT (SSTMTM) / STUDENT_MOVEMENT_LISTING (SSTMTML2)
SSTMTML2 is keyed by class number (SCLNUM equivalent SSMCCL), student number
(SSNUMB) and start date (SSMCSD) per the staged listing definition. Fields evidenced
by usage: SMTETX (entry transaction code; 11/12/22 kept), SSMCSD, SSMCED, SSMLPM,
SMTRSN, SMTCDT. SSTMTML2 and SSTMTM layouts: the listing is staged
(01_SOURCE_FILE\_SUBPROGRAMS\SSTMTML2.lf); the physical file is staged
(01_SOURCE_FILE\_SUBPROGRAMS\SSTMTM.pf).

### RUN_SCOPE_SCHOOLS (WRKDLC) / RUN_SCOPE_UNITS (WRKDPT)
Per-run physical file members (MBRGET/ADDMBR pattern). Rows written by the panel at
accept time; read by the batch extract for the per-class scope check.

### CLASS_INTAKE_EXTRACT
Per-run work file written by SST966: one row per in-scope student movement record
with entry transaction code 11, 12 or 22, per class in the OPNQRYF span view.
Physical file name: Unable to determine from source code beyond the staged usage.

### ENRICHED_REPORT_DATA
Written by SST968 (Not found in staging). Field list: Unable to determine from
source code.

### PRINT_OUTPUT (SST967RP / SST967R2)
Printer files. SST967RP: 180 lines, CPI 12. SST967R2: 132 lines, CPI 10, per the
OVRPRTF parameters. Page layouts: Unable to determine from source code.

## 4. Relationship Descriptions

| From | To | Relationship | Basis |
|---|---|---|---|
| Store Master | Run Scope: Schools | 1..* | Panel writes one scope row per in-scope store |
| Course Unit Listing | Run Scope: Course Units | 1..* | Panel writes one scope row per in-scope unit |
| Class Master | Student Movement Listing | 1..* | Listing is class-keyed over the movement master |
| Student Movement Listing | Class Intake Extract | *..* | SST966 keeps entry types 11/12/22 per in-scope class |
| Class Intake Extract | Enriched Report Data | 1..* | SST968 enrichment (program Not found; derivation: Unable to determine from source code) |
| Enriched Report Data | Print Output | *..1 | SST967 report directed to SST967RP (REP1) and/or SST967R2 (REP2) |

## 5. Key Design Notes

- The class selection is an OPNQRYF view over SGMCLS bounded by derived
  first-day/last-day dates of the YYYYMM span; there is no span cap.
- The per-class extraction is a SETLL + forward read of SSTMTML2 filtered to entry
  transaction codes 11/12/22 (screen note: "Only New Registered Students, NWI, RJN
  & COV Stud").
- Two active printer forms (both REP1 and REP2 live, unlike S552).
- Per-run physical file members isolate concurrent report runs.

## 6. Known Gaps and Migration Notes

- SST968 and SST967 are Not found in staging; the enriched work file name and both
  report layouts: Unable to determine from source code.
- SGMCLS DDS and the printer files' DDS are not staged; structure is documented from
  RPG usage and OVRPRTF parameters only.
- On migration, add a span limit or pagination for wide ranges, and replace the
  per-run member pattern and the OPNQRYF + per-class SETLL walk with an indexed
  query (class start date range + entry-type filter).

---

*End of SST965 ERD -- Business View v2.0, module S553.*
