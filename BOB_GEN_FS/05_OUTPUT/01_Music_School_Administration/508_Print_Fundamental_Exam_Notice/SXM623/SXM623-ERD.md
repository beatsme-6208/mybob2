# Print Fundamental Exam Notice
## Entity Relationship Diagram (Business View)

> **Module:** Print Fundamental Exam Notice (SXM623CL / SXM623, batch SXM618JQ / SXM618)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (mirror), BIBASSRC/CTLSRC / MMSRC (as applicable)
> **Physical Files:** SXM623 uses SGMEXML1, SGMGRDL1, SXMEAPL4, WRKEXM (output), TBLSTR, MENUCTL; SXM618 uses WRKEXM, SXMSDDL1, SXMSDH, SSTMST, SST508, MKTCIDL1, ECMMBR, SXMCAN, SXMESJL2, SXMMSJ, SXMSTD, TBLF04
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

1. **Screen phase (SXM623):** validates the run parameters and stages the
   eligible applications into the work file WRKEXM.
2. **Batch phase (SXM618):** reads the work file and, per application, gathers
   schedule, address, subject and reference data to print the notice.

| Business Entity | Physical File | Phase | Role in Module |
|---|---|---|---|
| Store Master | SGMEXML1 | screen | validates the examination centre |
| Grade Master | SGMGRDL1 | screen | validates the examination grade against the exam |
| Exam Application | SXMEAPL4 | screen | source of applications (status SXESTS 'S'), keyed by school + period + grade |
| Work Exam | WRKEXM | both | work file handed from screen to batch; holds application numbers (WXEAP#) |
| Schedule Header | SXMSDH | batch | schedule existence for the exam |
| Schedule Line | SXMSDDL1 | batch | per-candidate schedule; detail status 'S' on the exam date gates printing |
| Student Master | SSTMST | batch | name / address for enrolled students |
| Student Status | SST508 | batch | student status for address selection |
| Marketing Profile | MKTCIDL1 | batch | membership record pointer (RTRMEM) for mailing address |
| Membership | ECMMBR | batch | membership mailing address |
| Candidate | SXMCAN | batch | name / address for non-students |
| Exam Subject | SXMESJL2 / SXMMSJ / SXMSTD | batch | subjects printed on the notice |
| State Reference | TBLF04 | batch | state (region) lookup from the address |
| Menu Control | MENUCTL | screen / job | user session and output-queue control record |
| Table String | TBLSTR | screen | generic reference-table lookup |

Field names are documented only where the staged RPG evidence confirms them.

---

## 2. ERD Diagrams

### 2.1 Module ERD (mermaid source)

```mermaid
erDiagram
    STORE_MASTER ||--o{ EXAM_APPLICATION : "applications at school"
    GRADE_MASTER ||--o{ EXAM_APPLICATION : "grade level"
    EXAM_APPLICATION ||--o| WORK_EXAM : "staged when status is S"
    EXAM_APPLICATION ||--o| SCHEDULE_LINE : "candidate scheduled on exam date"
    STUDENT_MASTER ||--o{ EXAM_APPLICATION : "student name and address"
    CANDIDATE ||--o{ EXAM_APPLICATION : "non-student name and address"
    MARKETING_PROFILE ||--o| STUDENT_MASTER : "membership mailing address"
    EXAM_SUBJECT ||--o{ EXAM_APPLICATION : "subjects sat"
```

---

## 3. Entity Definitions

### 3.1 Store Master (SGMEXML1)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Store / school code | validated on input; unknown centre raises ERR2 |

### 3.2 Grade Master (SGMGRDL1)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | Grade code (GCODE) | chained on input; missing grade raises ERR30, mismatch with the exam raises ERR31 / ERR32 |

### 3.3 Exam Application (SXMEAPL4)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | School (STRNO) + period (YYMM) + grade (GRDNO) | keys the staged application read |
| SXESTS | Application status | value 'S' means the application is active and is staged for notice printing |
| (app no) | Application number | copied to the work file as WXEAP# |

### 3.4 Work Exam (WRKEXM)

| Field | Business Term | Evidence |
|---|---|---|
| WXEAP# | Application number | one work-file record per eligible application; written by SXM623, read by SXM618, cleaned up after the job |

### 3.5 Schedule Line (SXMSDDL1) and 3.6 Schedule Header (SXMSDH)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | candidate / exam / date keys | used to verify the candidate is scheduled on the exam date |
| (detail status) | Detail status | value 'S' means scheduled; applications without such a record are skipped (BP-1) |

### 3.7 Student Master (SSTMST) / 3.8 Student Status (SST508)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | student number | joined from the application |
| (name, address) | student name and home address | printed for enrolled students (BP-2) |

### 3.9 Marketing Profile (MKTCIDL1) / 3.10 Membership (ECMMBR)

| Field | Business Term | Evidence |
|---|---|---|
| RTRMEM | membership record pointer | used to fetch the membership mailing address where applicable (BP-2) |

### 3.11 Candidate (SXMCAN)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | candidate identifier | source of name and address for non-students (BP-2) |

### 3.12 Exam Subject (SXMESJL2 / SXMMSJ / SXMSTD)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | exam / subject keys | subject list printed on the notice (BP-4) |

### 3.13 State Reference (TBLF04)

| Field | Business Term | Evidence |
|---|---|---|
| (key) | address / state key | state text printed on the notice (BP-6) |

---

## 4. Relationship Descriptions

1. **Store Master to Exam Application** -- applications exist per school; the
   screen read is keyed by school + period + grade.
2. **Grade Master to Exam Application** -- the entered grade must be a valid
   grade and must agree with the exam (ERR30-32).
3. **Exam Application to Work Exam** -- one-to-zero-or-one: only applications
   with status 'S' are staged, so the work file is a filtered projection of
   the application file for one run.
4. **Exam Application to Schedule Line** -- an application is printable only
   if the candidate has a scheduled line (detail status 'S') on the exam date.
5. **Student / Candidate to Exam Application** -- every application resolves
   to exactly one name/address source: the student master for enrolled
   students, the candidate file for non-students.
6. **Marketing Profile to Student Master** -- optional membership mailing
   address for students (RTRMEM via MKTCIDL1 / ECMMBR).
7. **Exam Subject to Exam Application** -- the subject list shown on the
   notice comes from the exam subject files.

---

## 5. Key Design Notes

- WRKEXM is a transient hand-off object: built by the screen program, shared
  with the batch job via MBRGET / ADDMBR, and zapped after the job (ZAPMBR).
  It is not durable business data.
- Printing is gated twice: at staging time by application status (SXESTS =
  'S') and at print time by schedule status on the exam date (detail status
  'S'). Either gate excludes an application.
- The address block is the most branched part of the module: student vs
  non-student, plus membership address override, followed by SHIFTL
  compression.

---

## 6. Known Gaps and Migration Notes

- The overlay form SXM596A (back-of-page overlay referenced by SXM618JQ) is
  not staged: unable to determine from source code.
- DEV583CL (post-print email report) is not staged: unable to determine from
  source code.
- The commented-out SCHUAL chain and SGM527 call (change 09032C) leave an
  orphaned error-27 check in SXM623; see the Business Rules Wiki, Technical
  Observations.
- Exact physical key fields of the batch-phase files are evidenced only by
  their use in SXM618; confirm against DDS before migration.
