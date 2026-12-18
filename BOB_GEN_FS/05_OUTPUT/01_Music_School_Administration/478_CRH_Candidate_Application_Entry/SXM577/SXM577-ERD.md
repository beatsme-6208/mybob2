# CRH Candidate Application Entry
## Entity Relationship Diagram (Business View)
> **Module:** CRH Candidate Application Entry (SXM577CL / SXM577) -- S478
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD, MENUCTL (application writes done by SXM578 -- not staged)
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
| Exam Application | SXMEAP | Application # | Read: existence check, candidate # / type / grade / status load (writes via SXM578) |
| Student Master | SSTMST | Student # | Read: name for type-'1' candidates |
| Non-Student Candidate | SXMCAN | Candidate # | Read: name + candidate type (SXNTYP: 'C' Crestar / 'L' Licencee) for other candidates |
| Grade Master | GMGRD | Grade # | Read: grade name for the subjects-taken view |
| Field Table | TBLFLD | Table + value | Read: candidate type (STTYPE) descriptions |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

## 2. ERD Diagrams

### Figure 4 -- CRH Candidate Application Entry entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION }o--o| STUDENT_MASTER : "type 1 candidate is"
    EXAM_APPLICATION }o--|| NONSTUDENT_CANDIDATE : "other type candidate is"
    EXAM_APPLICATION }o--|| GRADE_MASTER : "for grade"
    EXAM_APPLICATION }o--|| CANDIDATE_TYPE : "classified by"
    EXAM_APPLICATION {
        string ApplicationNumber
        string CandidateNumber
        string CandidateType
        string Status
        string GradeNumber
    }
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
        string CrestarLicenceeType
    }
    GRADE_MASTER {
        string GradeNumber
        string GradeName
    }
    CANDIDATE_TYPE {
        string TypeCode
        string TypeDescription
    }
```

## 3. Entity Definitions

### 3.1 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| SXEAP# | numeric | Examination Application # (the module's key input) |
| SXNUMB | numeric | Candidate number (student # or non-student candidate #) |
| SXTYPE | char(1) | Candidate type ('1' = student, other = non-student; 'O' handled after SXM578) |
| SXESTS | char(1) | Application status ('C' = completed -- drives the subjects-taken flag) |
| SXGRDN | numeric | Exam grade number |

The application record itself is written by SXM578 (not staged); this program reads only.

### 3.2 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB | numeric | Student number |
| SSFNAM / SSLNAM / SSONAM | char | Name components, joined by SST508 for display |

### 3.3 Non-Student Candidate (SXMCAN)

| Field | Type | Business meaning |
|---|---|---|
| SXNUMB | numeric | Candidate number |
| SXCFNA / SXCLNA / SXCONA | char | Name components, joined by SST508 for display |
| SXNTYP | char(1) | Crestar/Licencee candidate type: 'C' = Crestar Centre, 'L' = Licencee; any other value -- including the blank left by the student path -- is rejected with error 03 on the Enter validation path |

Note: the 14 Feb 2011 amendment standardised the address fields in SXMCAN from 30 to 40
characters (program recompiled); the 09 Apr 2007 amendment added new fields to SXMCAN.

### 3.4 Grade Master (GMGRD)

| Field | Type | Business meaning |
|---|---|---|
| (grade #) | numeric | Exam grade number (keyed from the application's SXGRDN) |
| SXMGNM | char(8) | Grade name shown on the subjects-taken screen |

### 3.5 Field Table (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| FLD1 / FLD2 | char(6) | Key parts: table name ('STTYPE') + type value |
| TBLDSC | char(35/40) | Type description shown on screen |

### 3.6 Menu Control (MENUCTL)

Standard menu-control record, chained once at start-up.

## 4. Relationship Descriptions

- An **Exam Application** belongs to one candidate: a **Student Master** entry (type '1') or
  a **Non-Student Candidate** entry (other types).
- An **Exam Application** references one **Grade Master** entry (the exam grade) and is
  classified by a candidate **type** described in the **Field Table** (STTYPE).
- The Crestar/Licencee gate reads the candidate type from the **Non-Student Candidate**.

## 5. Key Design Notes

- All six files opened here are read-only (K / DISK); no UPDATE or WRITE operation exists in
  the staged program. Application writes are delegated to SXM578.
- The subjects-taken view (Cmd 03) passes eight parameters to SXM537: user #, application #,
  grade name, candidate #, candidate name, exam category, type description and the completed
  flag ('C' when SXESTS = 'C').
- The scroll keys first/last the application file directly (READ / READPS over SXMEAP).

## 6. Known Gaps and Migration Notes

- SXM578, SXM579 and SXM537 are not staged: the application entry, search and subjects-taken
  behaviours are "Unable to determine from source code."
- Physical definitions of the SX*/GM* files are not staged; field meanings are inferred from
  usage.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S478) |