# Pre_Exam Preparation Report
## Entity Relationship Diagram (Business View)

> **Module:** Pre_Exam Preparation Report (SXM574CL / SXM574 + SXM574JQ -> SXM575 / SXM576)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMEAPL2, SXMEAPL3, SGMEXML1, SGMEXM, SGMGRD, SGMDUR, TBLSTR, STCMST, SXMTCH, SCHUALL1, SCHUAL, WRKEAN, WRKEANL3, WRKEANL4, MENUCTL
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

The module is read-only across all master files; the only writes are to per-job private
members of the WRKEAN work file and to the printer files. The central entity is the
**Exam Application** record, exposed through the two orderings used by this module
(SXMEAPL2 for the selection gate, SXMEAPL3 for the report extraction). The Work File
aggregates application records into the two report projections (school + grade, and
school + teacher + grade).

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Application | SXMEAPL2 / SXMEAPL3 (orderings) | School + Period (SXMEAPL2); period-first ordering (SXMEAPL3, inferred) | Central -- candidates-exist gate (SXM574) and report extraction (SXM575/SXM576) |
| Examination Master | SGMEXML1 | Exam Code | Read-only -- code to internal exam number + name (screen) |
| Examination | SGMEXM | Exam Number | Read-only -- internal number to code + name (report header) |
| Grade Master | SGMGRD | Grade Number | Read-only -- grade filter (must belong to selected exam) and grade name |
| Grade Duration | SGMDUR | Grade Number | Read-only -- exam duration in minutes (report 1 only) |
| School/Store | TBLSTR | STRNUM | Read-only -- school validation and names |
| User School Access | SCHUALL1 | User Number + School Number | Read-only -- startup scan for the head-office gate (SCHDFS flag, store 150) |
| User School Access (original) | SCHUAL | (key per staged definition) | Read-only (by design) -- commented-out authority path (07032) |
| Teacher | STCMST | Teacher Number | Read-only -- teacher name for type '1' (report 2) |
| Teaching Teacher | SXMTCH | Teacher Number | Read-only -- teacher name for other types (report 2) |
| Work File (report 1) | WRKEAN / WRKEANL3 | School + Grade (aggregation key) | Per-job private -- candidate count and duration minutes per school and grade |
| Work File (report 2) | WRKEAN / WRKEANL4 | School + Teacher + Type + Grade (aggregation key) | Per-job private -- candidate count per school, teacher, grade |
| System Control | MENUCTL | (none; positional) | Screen and report header text |

---

## 2. ERD Diagrams

> **Figure 1 -- Pre_Exam Preparation Report: Entity Structure and Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_APPLICATION {
        numeric SchoolNumber
        numeric ExamPeriod
        numeric ReportSchool
        char Status
        numeric ExamNumber FK
        numeric GradeNumber FK
        numeric TeacherNumber
        char TeacherType
    }
    EXAMINATION_MASTER {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    EXAMINATION {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber FK
        string GradeName
    }
    GRADE_DURATION {
        numeric GradeNumber PK
        numeric DurationMinutes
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
    TEACHING_TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric StoreNumber
        char DefaultFlag
    }
    WORK_FILE_SCHOOL_GRADE {
        numeric SchoolNumber PK
        numeric GradeNumber PK
        numeric CandidateCount
        numeric TotalDurationMinutes
    }
    WORK_FILE_TEACHER_GRADE {
        numeric SchoolNumber PK
        numeric TeacherNumber PK
        char TeacherType PK
        numeric GradeNumber PK
        numeric CandidateCount
    }
    EXAM_APPLICATION }o--|| EXAMINATION_MASTER : "applies for exam"
    EXAM_APPLICATION }o--|| SCHOOL_STORE : "taken at school"
    EXAM_APPLICATION }o--|| GRADE_MASTER : "sits grade"
    GRADE_DURATION ||--o| GRADE_MASTER : "duration for grade"
    EXAM_APPLICATION }o--o| TEACHER : "examined by teacher type 1"
    EXAM_APPLICATION }o--o| TEACHING_TEACHER : "taught by other teacher types"
    EXAM_APPLICATION ||--o{ WORK_FILE_SCHOOL_GRADE : "aggregated by school and grade"
    EXAM_APPLICATION ||--o{ WORK_FILE_TEACHER_GRADE : "aggregated by school teacher and grade"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
```

**Figure 1:** Exam Application is the central entity (candidate applications). The
Examination Master and Examination registers resolve codes and numbers in opposite
directions; the Grade Master filters records to the selected exam and supplies the grade
name; the Grade Duration register supplies report 1's duration. The Work File entities
are the per-job aggregation projections actually printed by SXM575 and SXM576. User
School Access is the head-office gate reference (and, in the commented-out 07032 path,
the per-school authority reference via SCHUAL). The System Control master is omitted
from the diagram for size (header text only).

---

## 3. Entity Definitions

Field-level detail below is limited to fields provable from the staged program sources
(SXM574.RPG, SXM575.RPG, SXM576.RPG, SXM575RP.PRTF, SXM576RP.PRTF) because the physical
file definitions for most files are not staged.

### 3.1 Exam Application (SXMEAPL2 / SXMEAPL3)

**Purpose:** Candidate exam applications. SXMEAPL2 is keyed by school + period and is
used by SXM574 as the "candidates exist" gate (SETLL/READE). SXMEAPL3 is the ordering
read by SXM575 and SXM576 starting from the first record of the selected period.

> **Gap:** the physical file sources and key layouts are not staged. The SXMEAPL3
> ordering is inferred from the SETLL-by-period + sequential read in the report
> programs.

| Field | Business meaning | Notes |
|---|---|---|
| SchoolNumber (STRNO) | School number | part of SXMEAPL2 key (RTRREC) |
| ExamPeriod (PERIOD) | Exam period YYYYMM | part of SXMEAPL2 key (RTRREC); SETLL key for SXMEAPL3 |
| ReportSchool (SXESTR) | School the record reports under (zero = all-school master) | drives the report school grouping |
| Status (SXESTS) | Record status | only 'A' (active) records are reported |
| ExamNumber (SXMNUM) | Internal exam number | must equal the selected exam number |
| GradeNumber (SXGRDN) | Grade number | resolved via Grade Master; aggregation key part |
| TeacherNumber (SXETCH) | Teaching teacher number | report 2 column; aggregation key part |
| TeacherType (SXETTY) | Teacher type flag | '1' -> Teacher Master, other -> Teaching Teacher Master |

### 3.2 Examination Master (SGMEXML1)

**Purpose:** Register of examination codes. Read-only; SXM574 chains it on the exam
code to load the internal exam number and name.

> **Gap:** the physical file source is not staged; fields below are those provable from
> the program usage.

| Field | Business meaning | Notes |
|---|---|---|
| ExamCode (EXAM) | 8-character exam code | key; typed/searched on SCRN1 row 9 |
| ExamNumber (SXMNUM) | Internal numeric exam number | loaded into EXMNUM; passed to the batch job |
| ExamName (SXMNAM) | Exam description | shown on SCRN1 row 10 |

### 3.3 Examination (SGMEXM)

**Purpose:** Examination register keyed by internal number. Read-only; SXM575/SXM576
chain it to print the exam code and name in the report header (blanks if not found).

> **Gap:** file definition not staged. Provable fields: exam number (lookup), exam code
> (SXMSNM), exam name (SXMNAM).

### 3.4 Grade Master (SGMGRD)

**Purpose:** Register of grades per exam. Read-only; the reports chain it to keep only
grades of the selected exam (SXMNUM must match) and to print the grade name (SXMGNM);
SXM575 additionally requires a Grade Duration record.

> **Gap:** file definition not staged. Provable fields: grade number (SXGRDN lookup),
> exam number (SXMNUM), grade name (SXMGNM).

### 3.5 Grade Duration (SGMDUR)

**Purpose:** Register of examination durations per grade. Read-only; SXM575 chains it on
the grade number and uses the duration in minutes (SXDDUR) as the report's duration
base. Records whose grade has no duration are excluded from report 1.

> **Gap:** file definition not staged. Provable fields: grade number (SXGRDN lookup),
> duration minutes (SXDDUR).

### 3.6 School/Store (TBLSTR)

**Purpose:** Register of schools and stores. Read-only; validates the selected school
and supplies the short name (STSHRT) for the screen and report centre column.
Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged; MMSRC).

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key; entered on SCRN1 row 5 |
| SchoolName (STRNAM) | Character 30 | Full name (not used by this module) |
| ShortName (STSHRT) | Character 8 | Short name on the screen (row 5) and in both reports |

### 3.7 User School Access (SCHUALL1)

**Purpose:** Register of the schools each user may access, keyed by internal user number
and school number. Scanned once at startup by SXM574 for the head-office gate: a record
with the default flag (SCHDFS) 'Y' for a user whose SGM580 school is 150 enables the
"By Teaching Teacher" report option.

> **Gap:** file definition not staged. Provable fields: user number (INNUMB lookup),
> school number (STRNO lookup), store number in record (STRNUM), default flag (SCHDFS).

### 3.8 User School Access (SCHUAL)

**Purpose:** Register used by the original (07032) per-school authority check; the chain
and the SGM527 call are commented out in the staged source. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

### 3.9 Teacher (STCMST) and Teaching Teacher (SXMTCH)

**Purpose:** Registers of teacher names (three name components each). Read-only; report
2 (SXM576) selects the register by teacher type ('1' -> STCMST with STFNAM/STLNAM/STONAM,
other -> SXMTCH with SXFNAM/SXLNAM/SXONAM) and assembles the display name via SST508
into a 40-character field.

> **Gap:** SXMTCH definition not staged (the SXM576 header notes a 2011 recompile after
> its address fields grew from 30 to 40 characters); STCMST is staged in another module
> folder (01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf).

### 3.10 Work File (WRKEAN + WRKEANL3 / WRKEANL4)

**Purpose:** Per-job aggregation store created by SXM574JQ (MBRGET/ADDMBR/OVRDBF) and
removed after the reports (ZAPMBR/DLTOVR). WRKEANL3 holds report 1's projection;
WRKEANL4 holds report 2's.

> **Gap:** file definitions not staged. Aggregation keys and fields below are provable
> from the KLIST/WRITER/UPDATR usage in SXM575/SXM576.

| Field | Business meaning | Notes |
|---|---|---|
| SchoolNumber (WXSSTR) | School the line reports under | WRKEANL3 key part 1 (30); WRKEANL4 key part 1 (30) |
| GradeNumber (WXGRDN) | Grade number | WRKEANL3 key part 6; WRKEANL4 key part 4 |
| TeacherNumber (WXETCH) | Teacher number | WRKEANL4 key part 2 |
| TeacherType (WXETTY) | Teacher type | WRKEANL4 key part 3 |
| ExamPeriod (SXEPER) | Exam period of the line | carried from the application record |
| CandidateCount (WCAN#) | Candidates aggregated on the line | incremented per application record |
| TotalDurationMinutes (WXRDIC) | Duration minutes aggregated on the line | report 1 only; from Grade Duration |

The WRKEANL3 key also carries three zeroed filler parts (EDATE, ENR1, ENR2, ENR3) used
in the program's chain key list; WRKEANL4 chains on (school, teacher, type, grade).

### 3.11 System Control (MENUCTL)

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
| R-001 | Exam Application | Examination Master | Many-to-one | Confirmed | SXM574 resolves the code to the internal exam number; the reports keep only records whose exam number equals the selected one. |
| R-002 | Exam Application | Examination (SGMEXM) | One-to-one (reverse) | Confirmed | SXM575/SXM576 chain SGMEXM on the internal exam number to print the code and name in the header. |
| R-003 | Exam Application | School/Store | Many-to-one | Confirmed | School number part of the SXMEAPL2 key; SXM574 validates the selection against TBLSTR; reports print the centre short name. |
| R-004 | Exam Application | Grade Master | Many-to-one | Confirmed | Grade must exist and belong to the selected exam (SXMNUM match); grade name printed. |
| R-005 | Grade Duration | Grade Master | One-to-one (optional) | Confirmed | SXM575 skips records whose grade has no duration record; SXM576 does not use durations. |
| R-006 | Exam Application | Teacher / Teaching Teacher | Many-to-one, conditional | Confirmed | Teacher type flag selects STCMST ('1') or SXMTCH (other); name assembled by SST508 (report 2 only). |
| R-007 | Exam Application | Work File (report 1) | One-to-many (aggregation) | Confirmed | Per-job counts of candidates and duration minutes per school and grade. |
| R-008 | Exam Application | Work File (report 2) | One-to-many (aggregation) | Confirmed | Per-job counts of candidates per school, teacher, type, and grade. |
| R-009 | User School Access (SCHUALL1) | School/Store | Many-to-one | Confirmed | Startup scan for the head-office gate (store 150 + SCHDFS='Y'). |
| R-010 | User School Access (SCHUAL) | School/Store | Many-to-one | Confirmed | Original authority reference; chain commented out in staged source (07032). |
| R-011 | SXM574 (module) | Exam Application (SXMEAPL2) | Read-only scan | Confirmed | SETLL/READE at (school, period) to confirm application data exists before submission. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | No master file is written; SXM574 performs only read/chain access, and SXM575/SXM576 write only to the private WRKEAN members and the printer files. |
| Per-job private work file | SXM574JQ creates a private member of WRKEAN (MBRGET + ADDMBR + OVRDBF), builds the logical files WRKEANL3/WRKEANL4 on it (ADDLFMBR + OVRDBF), and removes everything after the reports (ZAPMBR + DLTOVR *ALL), so concurrent jobs do not mix data. |
| Aggregation before print | Both reports first aggregate the application records into work-file lines (count, plus duration minutes for report 1) and then print the aggregated lines -- the report is a projection, not a record listing. |
| Status filter | Only records with status 'A' (active) are aggregated. |
| Two name registers | Report 2 teacher names come from one of two registers selected by a 1-character type flag on the application record. |
| Head-office gate | The teacher report option is indicator-gated in the display file and set from a one-time SCHUALL1 scan (store 150 + SCHDFS='Y'); the indicator is never cleared during the session. |
| Page break at 50 lines | OVRFLW reprints the header after every 50 printed lines on the 132-column page. |
| MENUCTL positional access | No key field; chained on key 1. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Physical definitions not staged | SXMEAPL2/SXMEAPL3, SGMEXML1, SGMEXM, SGMGRD, SGMDUR, SCHUALL1, SXMTCH, WRKEAN file definitions are absent from staging (STCMST is staged under the SST930 module folder); only field usage is provable from the programs. | ERD field lists are partial; key layouts of the two application orderings are inferred. |
| Candidates-exist gate is positional | SXM574's SETLL/READE on SXMEAPL2 does not verify the read record's key equals the selection; a later period/school record also passes as staged. | The gate's exact selectivity cannot be confirmed without the SXMEAPL2 key definition. |
| Authority chain commented out | The SCHUAL chain and SGM527 call are commented out (07032) while the flag test remains active; the flag is never assigned in the staged source. | Security-relevant behaviour cannot be verified from staging. |
| Flag and type codes undocumented | SCHDFS (head-office gate) and the teacher type codes ('1' vs other) have no in-source documentation. | Business meaning of both: Unable to determine from source code. |
| No FK constraints | All referential integrity is application-enforced. | Direct database operations bypass checks. |
| Work-file utilities unconfirmed | MBRGET, ADDMBR, ZAPMBR live libraries are unconfirmed (staged copies in _SUBPROGRAMS only). | Migration inventory must include these shared CL/RPG utilities. |

---

## 7. Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Section 2 | Exam Application central; exam, grade, duration, school, teacher and access references plus the two work-file projections |

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for SXM574 (S504) from staged source |

---

*End of SXM574 ERD (Business View v2.0)*
*Physical field names confirmed from local reads of 01_SOURCE_FILE\SXM574_Pre_Exam_Preparation_Report\* plus staged TBLSTR.pf and SCHUAL.pf*
*Business descriptions derived from SXM574FM DDS labels and SXM575RP/SXM576RP column headings*
