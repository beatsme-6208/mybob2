# Gen YMS Examiner Royalty Details
## Entity Relationship Diagram (Business View)
> **Module:** Gen YMS Examiner Royalty Details (SXM650CL / SXM650) -- S480
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** GMEXML1, SXMSDHL2, SXMEPR, SXMSDD, SXMEAP, TBLSTR, TBLSTX, MENUCTL, MENUPRF (royalty records written by SXM649 -- not staged)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026
---
## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Master | GMEXML1 | Exam # | Read: exam code validation + number/name load |
| Exam Schedule Header | SXMSDHL2 | Exam # | Read: batch headers for the selection list (status 'C', date month = period) |
| Exam Result | SXMEPR | Facility + School + Batch | Read: result status check (skip header on non-'V') |
| Exam Schedule Detail | SXMSDD | Batch # | Read: candidate details (status 'C') for the candidate count |
| Exam Application | SXMEAP | Application # | Read: application status 'C' required for a candidate to count |
| School | TBLSTR / TBLSTX | School # | Read: centre short name; YMS registration + active-school flag |
| Menu User Profile | MENUPRF | User id | Read: signed-on user id to user number |
| Examiner Royalty Record | (written by SXM649 -- file not staged) | unknown | The record this module exists to generate; no direct access here |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

## 2. ERD Diagrams

### Figure 4 -- Gen YMS Examiner Royalty Details entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER }o--|| EXAM_MASTER : "for exam code"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL : "held at school"
    EXAM_SCHEDULE_HEADER ||--o{ EXAM_RESULT : "batch results"
    EXAM_SCHEDULE_HEADER ||--o{ SCHEDULE_DETAIL : "batch details"
    SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "candidate applied via"
    EXAM_RESULT }o--|| EXAM_SCHEDULE_HEADER : "keyed by batch"
    MENU_USER_PROFILE }o--o| SCHOOL : "authorises school access"
    EXAMINER_ROYALTY_RECORD }o--|| EXAM_SCHEDULE_HEADER : "generated for batch"
    EXAM_MASTER {
        string ExamNumber
        string ExamName
    }
    EXAM_SCHEDULE_HEADER {
        string ExamNumber
        string BatchNumber
        string SchoolNumber
        string ScheduleDate
        string HeaderStatus
        string ExaminerNumber
    }
    EXAM_RESULT {
        string FacilityId
        string SchoolNumber
        string BatchNumber
        string ResultStatus
    }
    SCHEDULE_DETAIL {
        string BatchNumber
        string ApplicationNumber
        string DetailStatus
    }
    EXAM_APPLICATION {
        string ApplicationNumber
        string ApplicationStatus
    }
    SCHOOL {
        string SchoolNumber
        string CentreShortName
        string ActiveSchoolFlag
    }
    MENU_USER_PROFILE {
        string UserId
        string UserNumber
    }
    EXAMINER_ROYALTY_RECORD {
        string BatchNumber
        string SchoolNumber
        string ExaminerNumber
        string ExamPeriod
    }
```

Note: EXAMINER_ROYALTY_RECORD is drawn as a logical entity -- its physical file is written by
SXM649 (not staged); attributes shown are the identifiers passed by this module.

## 3. Entity Definitions

### 3.1 Exam Master (GMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| SXMNUM | numeric | Exam number (the Exam Code input) |
| SXMNAM | char | Exam name, displayed next to the code |

### 3.2 Exam Schedule Header (SXMSDHL2)

| Field | Type | Business meaning |
|---|---|---|
| (exam #) | numeric | Key path: read sequentially per exam number |
| SXSBCH | numeric | Schedule batch number (selection key per row) |
| SXSSTR | numeric | School number |
| SXSDTE | date | Schedule date (YYYYMMDD; first 6 chars must equal the Exam Period) |
| SXSSTS | char(1) | Header status ('C' = completed/confirmed -- required) |
| SXEXMN | numeric | Examiner number (passed to the royalty generation) |

### 3.3 Exam Result (SXMEPR)

| Field | Type | Business meaning |
|---|---|---|
| (facility id + school + batch) | composite | Key: facility id (set to 0), school number, batch number |
| SXPSTS | char(1) | Result status; a record with a status other than 'V' skips the header |

### 3.4 Exam Schedule Detail (SXMSDD)

| Field | Type | Business meaning |
|---|---|---|
| SXSBCH | numeric | Batch number (read sequentially per batch) |
| SXDSTS | char(1) | Detail status ('C' = completed -- required to count a candidate) |
| SXDAP# | numeric | Application number (chains the exam application) |

### 3.5 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| (application #) | numeric | Keyed from the detail's SXDAP# |
| SXESTS | char(1) | Application status ('C' = completed -- required to count a candidate) |

### 3.6 School (TBLSTR / TBLSTX)

| Field | Type | Business meaning |
|---|---|---|
| (school #) | numeric | Key: SXSSTR from the schedule header |
| STBSCI (TBLSTX) | char(1) | Active-school flag; 'Y' triggers the SGM527 access check |
| STSHRT (TBLSTR) | char(8) | Centre short name shown in the School column |

### 3.7 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| (user id) | char(10) | Key: signed-on user id from the job (SDS) |
| MENUSR | -- | User number used for the SGM527 access check |

### 3.8 Examiner Royalty Record (logical -- written by SXM649)

| Field | Type | Business meaning |
|---|---|---|
| Facility id / school / examiner / period / batch | mixed | Parameters passed per selected row |

Physical file name, key and full layout: "Unable to determine from source code." (SXM649 not
staged; this program opens no update-capable file.)

### 3.9 Menu Control (MENUCTL)

Standard menu-control record, chained once at start-up.

## 4. Relationship Descriptions

- An **Exam Schedule Header** belongs to one **Exam Master** entry (exam code) and one
  **School** entry (the school hosting the batch).
- Each header owns its **Exam Result** group and its **Exam Schedule Detail** rows (both
  keyed by the batch).
- A **Schedule Detail** row refers to one **Exam Application** (the candidate's application).
- A **Menu User Profile** authorises a user for a school (SGM527 gate on flagged schools).
- An **Examiner Royalty Record** is generated per selected header/batch by SXM649.

## 5. Key Design Notes

- All nine files opened here are read-only; no UPDATE or WRITE database operation exists in
  the staged program (the only writes are to the display subfile).
- The selection list rebuild (NEWOPT / LDSFLE) re-reads the whole exam-number group on every
  reload, applying all five eligibility gates (header status, period match, YMS school, user
  access, result status) plus the candidate-count gate.
- SXMEPR is keyed (facility id + school + batch); the facility id component is set to 0 when
  the school exists in TBLSTR.

## 6. Known Gaps and Migration Notes

- SXM649, SXM671 and SXM505 are not staged: royalty generation, the row detail view and the
  exam code search are "Unable to determine from source code."
- The royalty record's physical file, keys and layout are unknown from staged source.
- Physical definitions of the SX*/GM*/TBL* files are not staged; field meanings are inferred
  from usage.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S480) |