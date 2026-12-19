# Exam Candidate Application Listing
## Entity Relationship Diagram (Business View)

> **Module:** Exam Candidate Application Listing (SXM538CL / SXM538 + SXM539)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMEAPL2/4/5/6 (exam application orderings), SGMEXML1, TBLSTR, SGMGRD, SGMBSE, SGMCCU, STCMST, SXMTCH, SXMCAN, SSTCMST, SCHUAL, MENUCTL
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
7. [Diagram File Index](#7-diagram-file-index)
8. [Version History](#8-version-history)

---

## 1. Entity Overview

The module is read-only across many reference files. The central entity is the **Exam
Application** record, exposed through four orderings; the rest are reference masters used
by the selection gate (SXM538) and the report (SXM539).

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Application | SXMEAPL2 / SXMEAPL5 / SXMEAPL4 / SXMEAPL6 (orderings) | Centre + Period (SXMEAPL2); orderings 4/5/6 inferred | Central -- candidates exist gate (SXM538) and report lines (SXM539) |
| Examination Master | SGMEXML1 | Exam Code | Read-only -- code to internal number + name; report grade filter |
| Grade Master | SGMGRD | (grade number) | Read-only -- grade name in report |
| Instrument Base | SGMBSE | (instrument key) | Read-only -- instrument type name in report |
| Course Unit | SGMCCU | Course Unit key | Read-only -- course unit name in report |
| Teacher | STCMST | Teacher Number | Read-only -- staff teacher name in report |
| External Teacher | SXMTCH | Teacher Number | Read-only -- external teacher name in report |
| Exam Candidate | SXMCAN | Candidate Number | Read-only -- candidate name in report |
| Student | SSTCMST | Student Number | Read-only -- student candidate name in report |
| School/Store | TBLSTR | STRNUM | Read-only -- exam centre validation and name |
| User School Access | SCHUAL | SCHNUM + STRNUM | Read-only (by design) -- authority reference; chain commented out in staged source |
| System Control | MENUCTL | (none; positional) | Screen and report header text |

---

## 2. ERD Diagrams

> **Figure 1 -- Exam Candidate Application Listing: Entity Structure and Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION {
        numeric ExamCentreNumber
        numeric ExamPeriod
        numeric ApplicationNumber
        numeric ExamNumber FK
        numeric CandidateNumber
        char CandidateType
        numeric ReceiptNumber
        numeric GradeNumber FK
        char CourseCategory
        char InstrumentKey FK
        char ModelCode
        numeric TeacherNumber
        char TeacherType
        char CourseUnitKey FK
        char TakenStatus
    }
    EXAMINATION_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    SCHOOL_STORE {
        numeric SchoolNumber PK
        string SchoolName
        string ShortName
    }
    TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    EXAM_CANDIDATE {
        numeric CandidateNumber PK
        string CandidateName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric UserAccessLevel
    }
    EXAM_APPLICATION }o--|| EXAMINATION_MASTER : "applies for exam"
    EXAM_APPLICATION }o--|| SCHOOL_STORE : "taken at centre"
    EXAM_APPLICATION }o--o| TEACHER : "taught by"
    EXAM_APPLICATION }o--o| EXAM_CANDIDATE : "held by candidate"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
```

**Figure 1:** Exam Application is the central entity (candidate applications). The
Examination Master resolves the exam code; the School/Store master validates the centre;
Teacher and Exam Candidate masters supply names. User School Access is the authority
reference (chain commented out in staged source). Other masters (Grade, Instrument,
Course Unit, External Teacher, Student, System Control) are report lookups omitted here
for size.

---

## 3. Entity Definitions

Field-level detail below is limited to fields provable from the staged program sources
(SXM538.RPG, SXM539.RPG, SXM539RP.PRTF) because the physical file definitions for most
files are not staged.

### 3.1 Exam Application (SXMEAPL2 / SXMEAPL5 / SXMEAPL4 / SXMEAPL6)

**Purpose:** Candidate exam applications. Four orderings are used: SXMEAPL2 keyed by
exam centre + period (the "candidates exist" gate in SXM538), and SXMEAPL5, SXMEAPL4,
SXMEAPL6 used by SXM539 for the three sorting options (By Teaching Teacher#, By
Examination Grade, By Exam Application# respectively).

> **Gap:** the physical file source and the key layouts of SXMEAPL2/4/5/6 are not
> staged. The mapping of sort option to ordering is inferred from the SETLL/READE
> sequence in SXM539.

| Field | Business meaning | Notes |
|---|---|---|
| ExamCentreNumber (SXESTR) | Exam centre number | 3-digit; part of SXMEAPL2 key |
| ExamPeriod (period) | Exam period YYYYMM | part of SXMEAPL2 key |
| ApplicationNumber (SXEAP#) | Candidate receipt/application number | report column 1 |
| ExamNumber (SXMNUM) | Internal exam number | matched to the selected exam |
| CandidateNumber (SXNUMB) | Candidate/student reference number | drives name lookup |
| CandidateType (SXTYPE) | '1' = student master, else exam candidate register | selects name source |
| ReceiptNumber (SXPREC) | Candidate receipt number | report column |
| GradeNumber (SXGRDN) | Grade number | resolved via Grade Master |
| CourseCategory (SXSCAT) | Course category | report column |
| Instrument (SXEINS/SBASE/CAT/SCAT) | Instrument key parts | resolved via Instrument Base |
| ModelCode (SXEMDL) | Model code | report column |
| TeacherNumber (SXETCH) | Teaching teacher number | report column |
| TeacherType (SXETTY) | '0' = external teacher file, else staff teacher master | selects teacher source |
| CourseUnit (SXGCRS) | Course unit key | resolved via Course Unit |
| TakenStatus (SXESTS) | Taken status flag | last report column |

### 3.2 Examination Master (SGMEXML1)

**Purpose:** Register of examination codes. Read-only.

> **Gap:** the physical file source is not staged; fields below are those provable from
> the program usage.

| Field | Business meaning | Notes |
|---|---|---|
| ExamCode (EXAM) | 8-character exam code | key; typed on SCRN1 row 10 |
| ExamNumber (SXMNUM) | Internal numeric exam number | loaded into EXMNUM; passed to the report |
| ExamName (SXMNAM) | Exam description | shown on SCRN1 row 11 |

### 3.3 School/Store (TBLSTR)

**Purpose:** Register of schools and stores. Read-only. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key; entered on SCRN1 row 6 |
| SchoolName (STRNAM) | Character 30 | Full name displayed on SCRN1 row 6 (since 050819 change) |
| ShortName (STSHRT) | Character 8 | Short name in the report header |

### 3.4 Grade Master (SGMGRD)

**Purpose:** Register of grades per exam. Read-only; SXM539 chains it and keeps a
record only when the grade's exam number equals the selected exam number.

> **Gap:** file definition not staged. Provable fields: grade number (SXGRDN lookup),
> exam number (SXMNUM), grade name (SXMGNM).

### 3.5 Instrument Base (SGMBSE)

**Purpose:** Register of instruments. Read-only; SXM539 chains it on the application's
instrument key and displays the base name as the instrument type.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMBSE.pf` (staged; base name field SGBSNM).

### 3.6 Course Unit (SGMCCU)

**Purpose:** Register of course units. Read-only; SXM539 chains it on the course unit
key and displays the unit name (SGUSNM).
Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf` (staged).

### 3.7 Teacher (STCMST) and External Teacher (SXMTCH)

**Purpose:** Registers of staff teachers and external teachers. Read-only; the teacher
type flag selects which register supplies the name; names are assembled from three
name components via SST508.

> **Gap:** SXMTCH definition not staged; STCMST is staged in another module folder
> (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf).

### 3.8 Exam Candidate (SXMCAN) and Student (SSTCMST)

**Purpose:** Candidate name registers. Read-only; the candidate type flag selects which
register supplies the name; names are assembled from three name components via SST508.
SXMCAN is staged: `01_SOURCE_FILE\_SUBPROGRAMS\SXMCAN.pf`. SSTCMST definition not
staged.

### 3.9 User School Access (SCHUAL)

**Purpose:** Register of the schools each user may access. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf`.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

### 3.10 System Control (MENUCTL)

**Purpose:** Screen and report header text. Source library: BIBASSRC/CTLSRC.

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name in screen and report headers |
| ScreenTitle (CTLSCR) | Character 78 | Screen footer title |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | Exam Application | Examination Master | Many-to-one | Confirmed | SXM539 keeps a record only when the grade's exam number equals the selected exam number; SXM538 resolves the code to the internal exam number. |
| R-002 | Exam Application | School/Store | Many-to-one | Confirmed | Exam centre number part of the SXMEAPL2 key; SXM538 validates the centre against TBLSTR. |
| R-003 | Exam Application | Teacher / External Teacher | Many-to-one, conditional | Confirmed | Teacher type flag selects STCMST or SXMTCH; name assembled by SST508. |
| R-004 | Exam Application | Exam Candidate / Student | Many-to-one, conditional | Confirmed | Candidate type flag selects SXMCAN or SSTCMST; name assembled by SST508. |
| R-005 | Exam Application | Grade Master / Instrument Base / Course Unit | Many-to-one | Confirmed | Report lookups for grade name, instrument type, course unit name. |
| R-006 | User School Access | School/Store | Many-to-one | Confirmed | Authority reference; chain commented out in staged source (07032). |
| R-007 | SXM538 (module) | Exam Application (SXMEAPL2) | Read-only scan | Confirmed | SETLL/READE on centre + period to confirm at least one candidate exists. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | Neither SXM538 nor SXM539 writes to any database file; SXM539 writes only to the printer file SXM539RP. |
| Three physical sort orderings | The report selects among SXMEAPL5, SXMEAPL4, SXMEAPL6 by SETLL/READE; the sort option to ordering mapping is inferred from SXM539 (SEL '1' -> APPT5, '2' -> APPT4, '3' -> APPT6). |
| Conditional name sources | Both candidate and teacher names come from one of two registers, selected by a 1-character type flag on the application record. |
| Grade-driven exam filter | SXM539 filters on the Grade Master record's exam number matching the selected exam number -- records of other exams are skipped. |
| Page break at 48 lines | OVRFLW reprints the header after every 48 detail lines on the 132-column page. |
| MENUCTL positional access | No key field; chained on key 1. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Physical definitions not staged | SXMEAPL2/4/5/6, SGMEXML1, SGMGRD, SXMTCH, SSTCMST definitions are absent from staging; only field usage provable from the programs. | ERD field lists are partial; key layouts of the three sort orderings are inferred. |
| Exam code search not staged | SXM505 is absent; its behaviour is unknown. | Cmd03 search cannot be fully documented. |
| Authority chain commented out | The SCHUAL chain and SGM527 call are commented out (07032) while the flag test remains active; the flag is never assigned in the staged source. | Security-relevant behaviour cannot be verified from staging. |
| No FK constraints | All referential integrity is application-enforced. | Direct database operations bypass checks. |
| Report header mislabel | SXM539 header comment reads "Program Name : SXM534"; the program is SXM539. | Maintenance confusion only. |

---

## 7. Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Section 2 | Exam Application central; exam, school, teacher, candidate and access references |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM538 (S503) from staged source |

---

*End of SXM538 ERD (Business View v2.0)*
*Physical field names confirmed from local reads of 01_SOURCE_FILE\SXM538_Exam_Candidate_Application_Listing\* plus staged TBLSTR.pf, SCHUAL.pf, SGMBSE.pf, SGMCCU.pf, SXMCAN.pf*
*Business descriptions derived from COLHDG values, SXM538FM DDS labels, and SXM539RP column headings*
