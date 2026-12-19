# New Intake Report Fr Student Class
## Entity Relationship Diagram (Business View)

> **Module:** New Intake Report Fr Student Class (SST867; controller SST867CL; batch chain SST868JQ / SST872 / SST868 / SST869 / SST870 / SST871)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** TBLSTR, SGMCCUL1, SSTMTM, SSTMTML1, SGMCLS, SGMCCU, SGMCCT, WRKDLC, WRKDPT, WRKSST, WRKSSN, WRKSCN, MENUCTL, MENUPRF, SCHUAL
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
| Store Master | TBLSTR | School validation, school name, blank-school expansion to all stores |
| Course Unit Listing | SGMCCUL1 | Course unit validation, blank-unit expansion |
| Student Movement Transaction Master | SSTMTM | Source of the intake extraction (current start date range, start not equal end) |
| Student Movement Transaction Listing | SSTMTML1 | Per-student movement records read by the enrichment step |
| Class Master | SGMCLS | School of the class |
| Course Unit Master | SGMCCU | Unit short name |
| Course Master | SGMCCT | Course base, sub-subject, category, course short name |
| Run Scope: Schools | WRKDLC | Per-run work member holding the selected schools |
| Run Scope: Course Units | WRKDPT | Per-run work member holding the selected course units |
| Student Extract | WRKSST | Per-run work member written by SST872 |
| Student Report Data | WRKSSN | Per-run work member written by SST868, read by SST870 |
| Course Report Data | WRKSCN | Per-run work member written by SST869, read by SST871 |
| Menu Control | MENUCTL | Screen header/footer |
| User Preference | MENUPRF | Resolving the user number |
| User Authorised School | SCHUAL | Declared by the panel; the check that uses it is commented out (29022 amendment) |

## 2. ERD Diagrams

> **Figure -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ RUN_SCOPE_SCHOOLS : "in-scope stores"
    COURSE_UNIT_LISTING ||--o{ RUN_SCOPE_UNITS : "in-scope units"
    STORE_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    CLASS_MASTER ||--o{ STUDENT_MOVEMENT : "class records"
    STUDENT_MOVEMENT ||--o{ STUDENT_EXTRACT : "SST872 in month span"
    STUDENT_EXTRACT ||--o{ STUDENT_REPORT_DATA : "SST868 enriched"
    CLASS_MASTER ||--o{ STUDENT_REPORT_DATA : "school of class"
    COURSE_UNIT_MASTER ||--o{ STUDENT_REPORT_DATA : "unit short name"
    COURSE_MASTER ||--o{ STUDENT_REPORT_DATA : "course details"
    STUDENT_REPORT_DATA ||--o{ COURSE_REPORT_DATA : "SST869 course-level build"
    RUN_SCOPE_SCHOOLS ||--o{ STUDENT_EXTRACT : "filters run"
    RUN_SCOPE_UNITS ||--o{ STUDENT_EXTRACT : "filters run"
    USER_PREFERENCE ||--|| USER_AUTHORISED_SCHOOL : "user access"
    STORE_MASTER ||--o{ USER_AUTHORISED_SCHOOL : "authorised stores"
```

The student movement listing (SSTMTML1) is an access path over STUDENT_MOVEMENT
(keyed by student number) used by the enrichment step; it is not drawn as a separate
entity.

## 3. Entity Definitions

### STORE_MASTER (TBLSTR)
Fields used: STRNUM (store number, key), STRNAM (store name), MTRNUM (multi-store
indicator on the multi-selection path), STSHRT (short name), STRDST (district).
The full layout is staged; only the fields referenced by this module are listed.

### COURSE_UNIT_LISTING (SGMCCUL1)
Fields used: course unit code (key) and short-name/identity fields consumed by the
panel and batch steps. Exact field names beyond usage: Unable to determine from
source code for fields not referenced by the staged RPG.

### STUDENT_MOVEMENT (SSTMTM)
Fields used by the OPNQRYF extraction: SSNUMB (student number), SSMOCL (original
class number), SSMCCL (current class number), SSMCSD (current start date), SSMCED
(current end date), SMTRSN (exit reason), SSMLPM (last paid month), SMTETX (entry
transaction code), SMTXTX (exit transaction code), SMTCDT (creation date). Layout
staged in 01_SOURCE_FILE\_SUBPROGRAMS\SSTMTM.pf.

### CLASS_MASTER (SGMCLS)
Fields used: class number (key), school number. Other fields: Unable to determine
from source code (SGMCLS DDS not staged).

### COURSE_UNIT_MASTER (SGMCCU)
Fields used: unit number (key), unit short name. Layout: Unable to determine from
source code (SGMCCU DDS not staged).

### COURSE_MASTER (SGMCCT)
Fields used: course number (key), course base number, sub-subject, category, course
short name. Layout: Unable to determine from source code (SGMCCT DDS not staged).

### RUN_SCOPE_SCHOOLS (WRKDLC) / RUN_SCOPE_UNITS (WRKDPT)
Per-run physical file members (created via MBRGET/ADDMBR). Rows written by the panel
at accept time: one row per in-scope school / course unit. Read by the batch job to
bound the extraction.

### STUDENT_EXTRACT (WRKSST)
Written by SST872 from the OPNQRYF view over SSTMTM. One row per extracted student
movement record in the month span.

### STUDENT_REPORT_DATA (WRKSSN)
Written by SST868: student number, school, class number, unit, course, start/end
dates, last paid month, entry/exit transaction codes, enriched names. Sorted view
WRKSSN1 (school, course base, commencement month, course short name, unit short name,
class number, student number) feeds report SST870.

### COURSE_REPORT_DATA (WRKSCN)
Written by SST869 (program Not found). Sorted view WRKSCN1 (school, course base,
course short name, commencement month) feeds report SST871. Field list: Unable to
determine from source code.

### MENU_CONTROL (MENUCTL) / USER_PREFERENCE (MENUPRF)
Chained by key 1 / by user id respectively for screen header, user number and the
multi-selection context.

### USER_AUTHORISED_SCHOOL (SCHUAL)
Declared in the panel file specification; the check that reads it was commented out
by the 29022 amendment together with the SGM527 calls. Layout: Unable to determine
from source code (not staged).

## 4. Relationship Descriptions

| From | To | Relationship | Basis |
|---|---|---|---|
| Store Master | Run Scope: Schools | 1..* | Panel writes one scope row per in-scope store |
| Course Unit Listing | Run Scope: Course Units | 1..* | Panel writes one scope row per in-scope unit |
| Student Movement | Student Extract | 1..* | SST872 copies records matching the month span into the per-run member |
| Student Extract | Student Report Data | 1..* | SST868 enriches each extracted record |
| Class Master | Student Report Data | 1..* | One class master row per class number in the enriched rows |
| Course Unit Master | Student Report Data | 1..* | One unit master row per unit in the enriched rows |
| Course Master | Student Report Data | 1..* | One course master row per course in the enriched rows |
| Student Report Data | Course Report Data | *..1 | SST869 builds the course-level rows (program Not found; exact derivation: Unable to determine from source code) |

## 5. Key Design Notes

- Per-run physical file members (MBRGET/ADDMBR/OVRDBF/ZAPMBR pattern) isolate
  concurrent report runs; the same pattern repeats across the SST intake report
  family (SST567, SST965).
- The extraction itself is an OPNQRYF view over SSTMTM; the month bounds are derived
  from the YYYYMM inputs (first day of from-month to last day of to-month).
- Two report programs consume sorted views of the enriched work files (SST870
  student-level, SST871 course-level).
- SCHUAL remains declared but unused in active code after the 29022 amendment.

## 6. Known Gaps and Migration Notes

- SST869, SST870, SST871, SST872 and their printer files are Not found in staging;
  the WRKSCN layout and both report layouts: Unable to determine from source code.
- SGMCCU, SGMCCT, SGMCLS and SCHUAL DDS are not staged; only fields referenced by
  the staged RPG are documented.
- On migration, replace the per-run member pattern with per-run rows (e.g. a run-id
  column) and the OPNQRYF extraction with a query or view; re-introduce a store
  authorisation filter (see the disabled SGM527/SCHUAL check).

---

*End of SST867 ERD -- Business View v2.0, module S551.*
