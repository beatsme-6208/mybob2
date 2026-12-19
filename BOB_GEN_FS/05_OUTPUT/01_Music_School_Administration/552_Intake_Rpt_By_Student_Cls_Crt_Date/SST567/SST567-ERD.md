# Intake Rpt By Student Cls Crt Date
## Entity Relationship Diagram (Business View)

> **Module:** Intake Rpt By Student Cls Crt Date (SST567; controller SST567CL; batch chain SST568JQ / SST568 / SST569 / SST570)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SSTMTM (via listing SSTMTML5), WRKDLC, WRKDPT, WRKSST, SST570RP (printer), MENUCTL, MENUPRF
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
| Student Movement Transaction Master | SSTMTM | Parent file; layout staged |
| Student Movement Transaction Listing | SSTMTML5 | Creation-date-ordered access path used by the batch extraction |
| Run Scope: Schools | WRKDLC | Per-run work member holding the selected schools |
| Run Scope: Course Units | WRKDPT | Per-run work member holding the selected course units |
| Intake Extract | WRKSST (family pattern) | Per-run work member written by SST568 from the SETLL point onward |
| Enriched Report Data | Physical name: Unable to determine from source code | Written by SST569 (Not found), read by the SST570 report |
| Printer: Main Report | SST570RP | 180 lines, CPI 12 (OVRPRTF when REP1 = 'X') |
| Printer: Duplex Report | SST570R2 | Referenced by the commented-out REP2 path (271117) |
| Menu Control | MENUCTL | Screen header/footer |
| User Preference | MENUPRF | Resolving the user number |

## 2. ERD Diagrams

> **Figure -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ RUN_SCOPE_SCHOOLS : "in-scope stores"
    COURSE_UNIT_LISTING ||--o{ RUN_SCOPE_UNITS : "in-scope units"
    STUDENT_MOVEMENT ||--o{ STUDENT_MOVEMENT_LISTING : "creation-date order"
    STUDENT_MOVEMENT_LISTING ||--o{ INTAKE_EXTRACT : "SST568 from SETLL point"
    INTAKE_EXTRACT ||--o{ ENRICHED_REPORT_DATA : "SST569 enriched"
    ENRICHED_REPORT_DATA ||--o{ PRINT_OUTPUT : "SST570 via SST570RP"
    RUN_SCOPE_SCHOOLS ||--o{ INTAKE_EXTRACT : "filters run"
    RUN_SCOPE_UNITS ||--o{ INTAKE_EXTRACT : "filters run"
    USER_PREFERENCE ||--|| USER : "user number"
    USER ||--o{ STORE_MASTER : "authorised stores SGM527"
```

The student movement listing (SSTMTML5) is an access path over STUDENT_MOVEMENT
(keyed in creation-date order) and is drawn as a related entity for readability.

## 3. Entity Definitions

### STORE_MASTER (TBLSTR)
Fields used: STRNUM (store number, key), STRNAM (store name), and the fields consumed
by the multi-selection path. The full layout is staged; only the fields referenced by
this module are listed.

### COURSE_UNIT_LISTING (SGMCCUL1)
Fields used: course unit code (key) and identity fields consumed by the panel and
batch steps. Fields not referenced by the staged RPG: Unable to determine from
source code.

### STUDENT_MOVEMENT (SSTMTM)
Fields evidenced by usage: SSNUMB (student number), SSMCCL (current class number),
SSMCSD (current start date), SSMCED (current end date), SMTETX (entry transaction
code), SMTCDT (creation date), SMTRSN (exit reason), SSMLPM (last paid month). Layout
staged in 01_SOURCE_FILE\_SUBPROGRAMS\SSTMTM.pf.

### STUDENT_MOVEMENT_LISTING (SSTMTML5)
Creation-date-ordered listing over SSTMTM (DDS not staged; key order evidenced by
the SETLL WFRDT / forward read pattern in SST568.RPG).

### RUN_SCOPE_SCHOOLS (WRKDLC) / RUN_SCOPE_UNITS (WRKDPT)
Per-run physical file members (MBRGET/ADDMBR pattern). Rows written by the panel at
accept time: one row per in-scope school / course unit. Read by the batch job.

### INTAKE_EXTRACT (WRKSST)
Per-run work member. Cleared at the start of the batch step, then filled from the
creation-date SETLL point onward by SST568. Extract rows carry the extract type flag
(SWTYPE) as written.

### ENRICHED_REPORT_DATA
Written by SST569 (Not found in staging). Field list: Unable to determine from
source code.

### PRINT_OUTPUT (SST570RP / SST570R2)
Printer files. SST570RP: 180 lines, CPI 12 per OVRPRTF. SST570R2: duplex per the
commented-out REP2 path. Page layouts: Unable to determine from source code.

## 4. Relationship Descriptions

| From | To | Relationship | Basis |
|---|---|---|---|
| Store Master | Run Scope: Schools | 1..* | Panel writes one scope row per in-scope store |
| Course Unit Listing | Run Scope: Course Units | 1..* | Panel writes one scope row per in-scope unit |
| Student Movement | Student Movement Listing | 1:1 rows, different order | Listing is an access path keyed in creation-date order |
| Student Movement Listing | Intake Extract | *..* | SST568 copies rows from the SETLL point onward (filters commented out as of 271117) |
| Intake Extract | Enriched Report Data | 1..* | SST569 enrichment (program Not found; derivation: Unable to determine from source code) |
| Enriched Report Data | Print Output | *..1 | SST570 report directed to SST570RP when REP1 = 'X' |

## 5. Key Design Notes

- The extraction is a forward sequential walk of the creation-date listing from the
  from-date SETLL point; the creation-date upper bound, start-date range and
  entry-status filters that would bound the walk are commented out in the staged
  source (271117 amendment).
- Per-run physical file members (MBRGET/ADDMBR/OVRDBF/ZAPMBR pattern) isolate
  concurrent report runs.
- Only the REP1 printer override (SST570RP, 180 lines CPI 12) is active; the REP2
  duplex path and its "at least one report" check are commented out.

## 6. Known Gaps and Migration Notes

- SST569 and SST570 are Not found in staging; the enriched work file name and both
  report layouts: Unable to determine from source code.
- SSTMTML5 and the printer files' DDS are not staged; structure is documented from
  RPG usage and OVRPRTF parameters only.
- On migration, reconcile the disabled batch filters with the panel fields (restore
  the filters or remove the fields), and replace the per-run member pattern with
  per-run rows (run-id column) and the SETLL walk with a keyed query.

---

*End of SST567 ERD -- Business View v2.0, module S552.*
