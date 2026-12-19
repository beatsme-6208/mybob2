# Print Certificate Collection List
## Entity Relationship Diagram (Business View)

> **Module:** Print Certificate Collection List (SXM559CL / SXM559, report SXM560)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC / MMSRC (as applicable)
> **Physical Files:** screen phase: SXM559FM, SXMEAPL2, SGMEXML1, TBLSTR, MENUCTL; report phase: SXMEAPL2, SGMGRD, SSTMST, SST508, SXMCAN, STCMST, SXMTCH, SXM560RP (print)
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

1. **Screen phase (SXM559):** validates the school, period and exam code, and
   checks that the exam application file holds records for the period,
   including at least one record with the result-updated status.
2. **Report phase (SXM560):** scans the application records for the run,
   applies the grade and result gates, resolves names and teachers, and
   writes the collection listing.

| Business Entity | Physical File | Phase | Role in Module |
|---|---|---|---|
| Store Master | SGMEXML1 | screen | validates the school / store |
| Exam Application | SXMEAPL2 | both | source of the listing; status, result and teacher-type fields |
| Grade Master | SGMGRD | report | grade match gate per record |
| Student Master | SSTMST | report | name for enrolled students |
| Student Status | SST508 | report | student status for name resolution |
| Candidate | SXMCAN | report | name for non-students |
| YMS Teacher | STCMST | report | teacher name for teacher type not '0' |
| External Teacher | SXMTCH | report | teacher name for teacher type '0' |
| Menu Control | MENUCTL | screen / job | user session and output control record |
| Table String | TBLSTR | screen | generic reference-table lookup |

The listing itself (SXM560RP) is a print output, not a stored entity.

Field names are documented only where the staged RPG evidence confirms them.

---

## 2. ERD Diagrams

### 2.1 Module ERD (mermaid source)

```mermaid
erDiagram
    STORE_MASTER ||--o{ EXAM_APPLICATION : "applications at school"
    GRADE_MASTER ||--o{ EXAM_APPLICATION : "exam grade"
    EXAM_APPLICATION ||--o| COLLECTING_LISTING_LINE : "listed when result present"
    STUDENT_MASTER ||--o{ EXAM_APPLICATION : "student name"
    CANDIDATE ||--o{ EXAM_APPLICATION : "non-student name"
    YMS_TEACHER ||--o{ EXAM_APPLICATION : "YMS teacher"
    EXTERNAL_TEACHER ||--o{ EXAM_APPLICATION : "external teacher"
```

---

## 3. Entity Definitions

### 3.1 Store Master (SGMEXML1)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Store / school code | validated on input (ERR2) |

### 3.2 Exam Application (SXMEAPL2)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | school + period (+ exam) keys | SETLL / scan key for the listing |
| SXESTS | Application status | value 'C' means the result has been updated; gates both the accept (ERR7) and the listing (RP-4) |
| SXEORS | Result | must be non-blank for the record to be listed |
| SXETTY | Teacher type | '0' selects the external teacher file, otherwise the YMS teacher master (RP-7) |
| (app no) | Application number | combined with the period year (YY) to form the certificate number (RP-5) |

### 3.3 Grade Master (SGMGRD)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Exam grade | chained per record; mismatch with the exam causes the record to be skipped (RP-3) |

### 3.4 Student Master (SSTMST) / 3.5 Student Status (SST508)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | student number | joined when the candidate is an enrolled student (RP-6) |
| (name) | candidate name | printed on the listing |

### 3.6 Candidate (SXMCAN)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | candidate identifier | source of the name for non-students (RP-6) |

### 3.7 YMS Teacher (STCMST) / 3.8 External Teacher (SXMTCH)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Teacher number | joined per teacher type SXETTY (RP-7) |

### 3.9 Collecting Listing Line (SXM560RP, print)

| Field | Business Term | Evidence |
|---|---|---|
| (layout) | certificate number, name, teacher, signature column | "Examination Certificate Collection-Listing", SCS 132 form; result column removed in change 281223 |

---

## 4. Relationship Descriptions

1. **Store Master to Exam Application** -- applications exist per school; the
   listing scan is keyed by school + period.
2. **Grade Master to Exam Application** -- each application carries an exam
   grade; records whose grade does not match the exam are skipped.
3. **Exam Application to Collecting Listing Line** -- one-to-zero-or-one:
   only records with status 'C' and a non-blank result produce a listing
   line.
4. **Student / Candidate to Exam Application** -- every listed application
   resolves to exactly one name source: the student master for enrolled
   students, the candidate file for non-students.
5. **YMS / External Teacher to Exam Application** -- the teacher type field
   selects which teacher file provides the teacher name.

---

## 5. Key Design Notes

- The listing is a projection, not a report on stored report data: SXM560
  derives every line live from SXMEAPL2 at run time. No work file and no
  output database file are used; the only output is the print file.
- The same status field (SXESTS) is used twice with the same meaning
  ('C' = result updated): once on the screen to enable the accept (ERR7) and
  once in the report to gate each line (RP-4).
- The certificate number is derived (period year + application number), not
  stored -- it is a display rule, so the same application always maps to the
  same certificate number within its period.

---

## 6. Known Gaps and Migration Notes

- The search programs SGM526 and SXM505 are not staged: the interactive
  search behaviour is "Unable to determine from source code".
- The commented-out SCHUAL chain and SGM527 call (change 08032C) leave an
  orphaned error-3 check in SXM559; see the Business Rules Wiki, Modification
  History.
- The result column removal (change 281223) leaves a dead 15111C printing
  block in SXM560; it never fires because the result value is always blank.
- The physical key fields of SXMEAPL2 are evidenced only by their use in the
  staged RPG; confirm against DDS before migration.
