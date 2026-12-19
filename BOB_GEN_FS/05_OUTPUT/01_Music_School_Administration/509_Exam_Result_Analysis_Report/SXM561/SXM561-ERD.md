# Exam Result Analysis Report
## Entity Relationship Diagram (Business View)

> **Module:** Exam Result Analysis Report (SXM561CL / SXM561, batch SXM561JQ, reports SXM562 / SXM569 / SXM570 / SXM573)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC / MMSRC (as applicable)
> **Physical Files:** screen phase: SXM561FM, SCHUAL, SXMEAPL2, SGMEXML1, SGMGRD, STCMST, SXMTCH, SXMENR, TBLSTR, TBLFLD, MENUCTL; batch phase: WRKEAN (+ WRKEANL1 / WRKEANL2 / WRKEANL3), SXMEAPL2, SXMEAPL3, plus report-file sources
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

The module has two data phases:

1. **Screen phase (SXM561):** validates the selection (school, period, exam,
   teacher, examiner), applies the school authorisation check (SCHUAL), and
   resolves teacher / examiner references.
2. **Batch phase (SXM561JQ + one of SXM562 / SXM569 / SXM570 / SXM573):**
   aggregates the exam application and result data in a private work file and
   prints the chosen report layout.

| Business Entity | Physical File | Phase | Role in Module |
|---|---|---|---|
| School Authorisation | SCHUAL | screen | gates the selected school for the user (error 3) |
| Exam Application | SXMEAPL2 | both | exam application / result records for the school + period |
| Exam Application (level 3) | SXMEAPL3 | batch | deeper result detail used by the report programs |
| Exam Code | SGMEXML1 | screen | validates the entered exam code |
| Grade Master | SGMGRD | both | exam grade names for the report |
| YMS Teacher | STCMST | screen | YMS teacher master (teacher type '1') |
| External Teacher | SXMTCH | screen | non-YMS teacher file (teacher type '0') |
| Examiner Register | SXMENR | screen | examiner master resolved by the examiner search |
| Result Analysis Work | WRKEAN + WRKEANL1 / L2 / L3 | batch | per-run private aggregation work file and its three level members |
| Table Field / Table String | TBLFLD / TBLSTR | screen | generic reference lookups |
| Menu Control | MENUCTL | screen / job | user session and output control record |

Field names are documented only where the staged RPG evidence confirms them.

---

## 2. ERD Diagrams

### 2.1 Module ERD (mermaid source)

```mermaid
erDiagram
    EXAM_CODE ||--o{ EXAM_APPLICATION : "applications in period"
    GRADE_MASTER ||--o{ EXAM_APPLICATION : "exam grade"
    YMS_TEACHER ||--o{ EXAM_APPLICATION : "teaches"
    EXTERNAL_TEACHER ||--o{ EXAM_APPLICATION : "teaches"
    EXAMINER_REGISTER ||--o{ EXAM_APPLICATION : "examines"
    EXAM_APPLICATION ||--o{ RESULT_ANALYSIS_WORK : "aggregated per run"
```

---

## 3. Entity Definitions

### 3.1 School Authorisation (SCHUAL)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | user + school key | chained on Cmd 07; failure raises error 3 |
| OUTCDA | (authorisation outcome indicator field) | read by the screen program for the error-3 check |

### 3.2 Exam Application (SXMEAPL2) and 3.3 Exam Application level 3 (SXMEAPL3)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | school + period + exam keys | keys the application / result read for the run |
| (grade) | Exam grade (SXGRDN) | aggregation key for the by-grade report |
| (result) | result fields | aggregated into the work file by the report programs |

### 3.4 Exam Code (SGMEXML1)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Exam code | validated on input |

### 3.5 Grade Master (SGMGRD)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Grade code / exam grade | provides grade names for the report |

### 3.6 YMS Teacher (STCMST) / 3.7 External Teacher (SXMTCH)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Teacher number | resolved per teacher type: '1' to STCMST, '0' to SXMTCH |

### 3.8 Examiner Register (SXMENR)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Examiner number | resolved from the examiner search (SXM543CL) |

### 3.9 Result Analysis Work (WRKEAN + WRKEANL1 / L2 / L3)

| Field | Business Term | Evidence |
|---|---|---|
| (records) | aggregated result lines | written / updated by the report programs; one private member per job (MBRGET + ADDMBR + OVRDBF); level members added via ADDLFMBR; deleted after the job (ZAPMBR) |

---

## 4. Relationship Descriptions

1. **Exam Code to Exam Application** -- applications exist per exam and
   period; the run is scoped by school + period + exam code.
2. **Grade Master to Exam Application** -- each application carries an exam
   grade; the by-grade report aggregates on it.
3. **YMS / External Teacher to Exam Application** -- an application may carry
   a teaching teacher; the type flag selects which teacher file is joined.
4. **Examiner Register to Exam Application** -- an application may carry an
   examiner; the by-examiner reports aggregate on it.
5. **Exam Application to Result Analysis Work** -- the report programs
   aggregate the application / result records into the private work file for
   the run; the work file is transient and deleted afterwards.

---

## 5. Key Design Notes

- The work file is the only object this module writes to, and it is transient:
  created per job, shared between the job steps by OVRDBF, and zapped at the
  end. No master data is updated.
- The three level members (WRKEANL1 / L2 / L3) map one-to-one to three of the
  four report types; the by-grade report (SXM562) works directly on the base
  WRKEAN member.
- The teacher type flag ('1' YMS / '0' non-YMS) determines which of two
  physically separate teacher files is joined -- a classic OPM-era split that
  would normally be merged into one table with a type column at migration.

---

## 6. Known Gaps and Migration Notes

- The search programs SGM526, SXM505, STC501, STC621 and SXM543CL are not
  staged: the interactive search behaviour is "Unable to determine from source
  code".
- The physical key fields of the work file and of SXMEAPL2 / SXMEAPL3 are
  evidenced only by their use in the report programs; confirm against DDS
  before migration.
- The individual meanings of validation errors other than 3 and 17 (within
  the 1 to 21 matrix) are not preserved in the staged RPG text.
