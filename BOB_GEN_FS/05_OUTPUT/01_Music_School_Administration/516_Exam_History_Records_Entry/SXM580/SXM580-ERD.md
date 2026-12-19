# Exam History Records Entry
## Entity Relationship Diagram (Business View)
> **Module:** Exam History Records Entry (SXM580CL / SXM580) -- S516
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTMST, SXMCAN, TBLFLD, MENUCTL (history record file written by SXM582 -- not staged)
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
| Student Master | SSTMST | Student # | Read (type '1'): existence check + name components |
| Non-Student Candidate | SXMCAN | Candidate # | Read (other types): existence check + name components |
| Exam Candidate History Record | (written by SXM582 -- file not staged) | unknown | The record this module exists to create; no direct access here |
| Field Table | TBLFLD | Table + value | Read: candidate type (STTYPE) descriptions |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

## 2. ERD Diagrams

### Figure 4 -- Exam History Records Entry entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CANDIDATE_HISTORY }o--o| STUDENT_MASTER : "type 1 candidate is"
    EXAM_CANDIDATE_HISTORY }o--o| NONSTUDENT_CANDIDATE : "other type candidate is"
    EXAM_CANDIDATE_HISTORY }o--|| CANDIDATE_TYPE : "classified by"
    STUDENT_MASTER {
        string StudentNumber
        string FamilyName
        string LastName
        string OtherName
    }
    NONSTUDENT_CANDIDATE {
        string CandidateNumber
        string FirstNameComponent
        string LastNameComponent
        string OtherNameComponent
    }
    CANDIDATE_TYPE {
        string TypeCode
        string TypeDescription
    }
    EXAM_CANDIDATE_HISTORY {
        string CandidateReference
        string CandidateType
        string ApplicationRecord
    }
```

Note: EXAM_CANDIDATE_HISTORY is drawn as a logical entity -- its physical file is created by
SXM582 (not staged); attributes shown are the identifiers passed by this module.

## 3. Entity Definitions

### 3.1 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | numeric | Student number (candidate reference for type '1') |
| SSFNAM / SSLNAM / SSONAM | char | Family / last / other name components, joined by SST508 for display |

### 3.2 Non-Student Candidate (SXMCAN)

| Field | Type | Business meaning |
|---|---|---|
| SXNUMB | numeric | Candidate number (reference for non-student types) |
| SXCFNA / SXCLNA / SXCONA | char | Name components, joined by SST508 for display |

Note: the 14 Feb 2011 amendment standardised the address fields in SXMCAN from 30 to 40
characters (program recompiled); the 09 Apr 2007 amendment added new fields to SXMCAN.

### 3.3 Exam Candidate History Record (logical -- written by SXM582)

| Field | Type | Business meaning |
|---|---|---|
| Candidate reference | numeric | Student # or non-student candidate # (STUDN parameter) |
| Candidate type | char(1) | '1' = student; other values = non-student (TYPE parameter) |
| Add flag / application type | char | Passed to SXM581 / SXM582 (ADDFLG, APTYPE parameters) |

Physical file name, key and full layout: "Unable to determine from source code." (SXM582 not
staged; this program opens no update-capable file.)

### 3.4 Field Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| FLD1 / FLD2 | char(6) | Key parts: table name ('STTYPE') + type value |
| TBLDSC | char(35) | Type description shown on screen |

### 3.5 Menu Control (MENUCTL)

Standard menu-control record, chained once at start-up.

## 4. Relationship Descriptions

- An **Exam Candidate History Record** refers to either a **Student Master** entry (type '1')
  or a **Non-Student Candidate** entry (other types); exactly one of the two holds the
  candidate reference.
- The history record's candidate type is described by a **Field Table** (STTYPE) entry.
- This module only reads the two candidate files; the history record is created inside
  SXM582, which is not staged.

## 5. Key Design Notes

- All four files opened here are read-only (K / DISK); no UPDATE or WRITE operation exists
  in the staged program.
- The type '?' prompt (TBLF03) and description lookup (TBLF04) use the STTYPE table; the YN
  flag from TBLF04 gates the value (error 02 when not available).
- SST501 (student search) and SXM524 (non-student search) are the two lookup popups; both
  return a reference number that drives the chained existence check.

## 6. Known Gaps and Migration Notes

- SXM581 and SXM582 are not staged: the history record's physical file, keys and validation
  are "Unable to determine from source code."
- SXM524 is not staged: the non-standard search popup is undocumented beyond its parameters.
- Physical definitions of SSTMST / SXMCAN are not staged; field meanings are inferred from
  usage.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S477) |
| 2.0 | December 2026 | Copied+adapted to S516 (same program SXM580); S-No metadata 477 to 516 |