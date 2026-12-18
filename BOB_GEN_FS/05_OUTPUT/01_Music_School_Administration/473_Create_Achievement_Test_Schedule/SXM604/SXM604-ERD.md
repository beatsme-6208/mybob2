# Create New Achievement Test Schedule
## Entity Relationship Diagram (Business View)

> **Module:** Create New Achievement Test Schedule (SXM604CL / SXM604)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDH, GMSTD, SXMSTD, GMBSE, SGMEXML1, GMGRD, TBLSTR, SXMENR,
> STCMST, SXMTCH, SXMIVG, SXMEAPL2, SXMECA, WRKEXM, MENUCTL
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

Fifteen files are referenced by the SXM604 module. The central entity is the **Exam
Schedule Header** (SXMSDH, accessed via record format SDHL3 for the examiner clash
scan). The **Exam Application List** (SXMEAPL2) and **Exam Work File** (WRKEXM) become
active on the Cmd07 accept path: VALID copies matching application rows into the work
file before SXM601CL is called. The remaining files are read-only reference masters used
for validation and name resolution.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH (record format SDHL3) | SCSRC | Date (scan) | Examiner clash scan: non-void rows for the schedule date |
| Exam Studio Master | GMSTD | SCSRC | Studio + school | Studio validation on Enter |
| Exam Studio (search copy) | SXMSTD | SCSRC | Studio + school | Cmd03 studio-search existence check |
| Exam Base | GMBSE | SCSRC | Type + base + 2 categories | Exam-type description resolution (type, base, and two category values keyed) |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) | Exam code validation; exam number/name resolution |
| Grade Master Lookup | GMGRD (record format GRDL1) | SCSRC | Grade code | Grade validation, grade number/description, exam-match test |
| Grade Master | GMGRD | SCSRC | Grade number | Resolves exam number of grade entries (VALID and CHKNER) |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Centre validation, centre short name |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner existence, type, real number |
| Teacher Master | STCMST | SCSRC | Teacher number | Teacher examiner name (no quit-date check in this module) |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Non-teacher examiner name |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner number (sequential scan) | Invigilate-grade validity window per examiner |
| Exam Application List | SXMEAPL2 | SCSRC | School + year-month | VALID scan on Cmd07: candidate application rows |
| Exam Fundamental Flag | SXMECA | SCSRC | Exam number | VALID gate: fundamental flag / application status test |
| Exam Work File | WRKEXM | -- | Keyed output | VALID writes matching application rows here on Cmd07 |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Test Schedule and Validation Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric SchoolNumber
        numeric ScheduleYMD
        numeric StudioNumber
        string ScheduleStatus
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
    }
    EXAM_STUDIO_MASTER {
        numeric StudioNumber PK
        numeric SchoolNumber
        string StudioDescription
    }
    EXAM_BASE {
        string ExamType
        numeric BaseNumber
        numeric CategoryOne
        numeric CategoryTwo
        string BaseName
    }
    EXAM_CODE_LOOKUP {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    GRADE_MASTER_LOOKUP {
        string GradeCode PK
        numeric ExamNumber
        numeric GradeNumber
        string GradeDescription
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    EXAMINER_MASTER {
        numeric ExaminerNumber PK
        numeric ExaminerRealNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    CONTRACT_TEACHER_MASTER {
        numeric ContractTeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    EXAMINER_INVIGILATE_GRADE {
        numeric ExaminerNumber
        numeric GradeExamNumber
        numeric ValidFromDate
        numeric ValidToDate
    }
    EXAM_APPLICATION_LIST {
        numeric SchoolNumber
        numeric YearMonth
        numeric GradeNumber
        numeric ExamNumber
        numeric ApplicationNumber
        string ApplicationStatus
        string FundamentalFlag
    }
    EXAM_FUNDAMENTAL_FLAG {
        numeric ExamNumber PK
        string FundamentalFlag
        string ApplicationStatus
    }
    EXAM_WORK_FILE {
        numeric ApplicationNumber
        numeric ExamNumber
        string EntryType
        numeric GradeNumber
        numeric EntryNumber
        string ExamModel
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_HEADER }o--|| EXAM_STUDIO_MASTER : "held in studio"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_CODE_LOOKUP : "references exam"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--o{ EXAMINER_MASTER : "staffed by examiners"
    EXAM_STUDIO_MASTER }o--|| SCHOOL_MASTER : "located at school"
    EXAM_CODE_LOOKUP ||--o{ GRADE_MASTER_LOOKUP : "exam has grades"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "type 1 is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "other type is contract"
    EXAMINER_MASTER ||--o{ EXAMINER_INVIGILATE_GRADE : "has grade windows"
    EXAMINER_INVIGILATE_GRADE }o--|| GRADE_MASTER_LOOKUP : "grade entry"
    EXAM_APPLICATION_LIST }o--|| GRADE_MASTER_LOOKUP : "grade number"
    EXAM_APPLICATION_LIST }o--|| EXAM_FUNDAMENTAL_FLAG : "exam flag gate"
    EXAM_APPLICATION_LIST ||--o| EXAM_WORK_FILE : "copied by VALID"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

> **Rendering note:** the EXAM_FUNDAMENTAL_FLAG entity shows the fields VALID branches
> on (fundamental flag and application status); its full layout is not staged. The
> EXAMINER_MASTER / TEACHER_MASTER and CONTRACT_TEACHER_MASTER relationships are
> application-enforced type dispatch (type '1' = teacher, all other types = contract
> teacher). All relationships are application-level validations, not stored foreign keys.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Schedule Header (SXMSDH, record format SDHL3)

**Purpose:** The exam schedule records. SXM604 performs one scan: the examiner clash
scan via SXMSDH record format SDHL3 positioned at the schedule date. Rows with status
'V' are skipped and same-school rows are skipped by design (see Key Design Notes).
Start/end times are NOT read by this module.

> **Gap:** the SXMSDH file source is not staged. The fields below are those provable
> from SXM604.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Same-school rows skipped in the clash scan |
| Schedule Date (YMD) | via RTRENR key | Numeric 8,0 | Scan key | Converted from the keyed date via DAT507 |
| Schedule Status | SXSSTS | Character 1 | -- | 'V' = void; void rows skipped |
| Examiner Slot 1 | SXEEM1 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 2 | SXEEM2 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 3 | SXEEM3 | Numeric (inferred) | -- | Cross-school clash test |

---

### 3.2 Exam Studio Master (GMSTD; SXMSTD for the search check)

**Purpose:** Register of exam studios. Read-only. GMSTD is chained on Enter (RTRSTD =
school + studio); SXMSTD is chained after the Cmd03 search returns.

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Studio Number | STDNO / key field | Numeric 3,0 (inferred) | PK with school (inferred) | The keyed Studio For Test |
| School Number | STRNO / key field | Numeric 3,0 (inferred) | PK with studio (inferred) | The entered centre |
| Studio Description | SXIDSC | Character (inferred) | -- | Displayed as STDDSC (Cmd03 path) |

---

### 3.3 Exam Base (GMBSE)

**Purpose:** Exam base/type register. Chained on Enter via RTRBSE (four key fields:
type, base, and two category values) to resolve the exam-type description. If the chain
misses, the type is left blank without error.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type | SXITYP (key field 1) | Character/numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Number | SBASE (key field 2) | Numeric 3,0 (inferred) | Part of RTRBSE key | Initialised to 0; never re-keyed in this module |
| Category One | CAT (key field 3) | Numeric 3,0 (inferred) | Part of RTRBSE key | Initialised to 0 |
| Category Two | SCAT (key field 4) | Numeric 3,0 (inferred) | Part of RTRBSE key | Initialised to 0 |
| Base Name | SGBSNM | Character (inferred) | -- | Resolved into the exam-type display field (8 chars) |

---

### 3.4 Exam Code Lookup (SGMEXML1)

**Purpose:** Code-keyed view over the exam master family. Chained on the keyed exam code
to validate it and resolve the exam number and name. No exam-type restriction is applied
(the fundamental test is commented out).

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM / chain field | Character 8 | PK (inferred) | The keyed/searched Examination Code |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Stored as EXMNUM; used in grade-match and invigilate checks |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

---

### 3.5 Grade Master Lookup (GMGRD, record format GRDL1)

**Purpose:** Grade register accessed via a renamed record format. Chained on the keyed
grade code to validate it, resolve the grade number and description, and test the exam
match. GMGRD is also chained (unrenamed) from VALID and CHKNER to resolve grade-entry
exam numbers.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | GCODE / chain field | Character 8 (inferred) | PK (inferred) | The keyed Examination Grade |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the scheduled exam number (ERR,32) |
| Grade Number | SXMGNU | Numeric (inferred) | -- | Stored as GRDNO; passed to SXM601CL |
| Grade Description | SXMGDS | Character (inferred) | -- | Displayed as GRDDSC |

---

### 3.6 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read-only. Centre validation
and short-name display.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The Achievement Test Centre on the screen |
| Store Name | STRNAM | Character 30 | -- | Not displayed by this module |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name (CTRNAME) |

---

### 3.7 Examiner Master (SXMENR)

**Purpose:** Register of examiners. Read-only. Chained for each keyed examiner (slots
1-3).

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | EN1/EN2/EN3 / chain field | Numeric 8,0 (inferred) | PK (inferred) | The keyed examiner number |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '1' = teacher, else contract teacher |

---

### 3.8 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

**Purpose:** Name sources for examiner display, dispatched by examiner type. SST508
formats the name from the three name parts. No quit-date check in this module. SXMTCH
address fields were widened from 30 to 40 characters on 18 Feb 2011 (recompile note in
the program header).

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | EXMN1 / chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result TNAME (40) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for non-type-1 examiners |

---

### 3.9 Examiner Invigilate Grade (SXMIVG)

**Purpose:** Per-examiner invigilate-grade validity window. Scanned sequentially per
examiner (SETLL/READE), slots 1-3.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | NER# / chain field | Numeric 8,0 (inferred) | Scan key | SETLL/READE per examiner |
| Grade Exam Number | SXIGNU | Numeric (inferred) | -- | Chained to the Grade Master |
| Valid From Date | SXISDT | Numeric 8,0 (inferred) | -- | Exam date must be >= this |
| Valid To Date | SXIEDT | Numeric 8,0 (inferred) | -- | Exam date must be <= this; zero treated as 99999999 |

---

### 3.10 Exam Application List (SXMEAPL2)

**Purpose:** Per-school, per-month register of exam applications. Scanned sequentially
on Cmd07 (VALID): rows whose grade number matches the keyed grade and whose exam matches
the scheduled exam are candidates for copying to the Exam Work File.

> **Gap:** file source is not staged. Fields below are provable from VALID usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | STRNO / key field 1 | Numeric 3,0 (inferred) | PK part (inferred) | From RTRCAN |
| Year-Month | YYMM / key field 2 | Character 6 (inferred) | PK part (inferred) | Left 6 digits of the schedule YMD |
| Grade Number | SXGRDN | Numeric (inferred) | -- | Must equal the keyed grade number |
| Exam Number | SXMNUM | Numeric (inferred) | -- | Resolved via GMGRD; must equal EXMNUM |
| Application Number | SXEAP# | Numeric (inferred) | -- | Copied to WRKEXM (WXEAP#) |
| Application Number (work) | SXNUMB | Numeric (inferred) | -- | Copied to WRKEXM (WXNUMB) |
| Entry Type | SXTYPE | Character (inferred) | -- | Copied to WRKEXM (WXTYPE) |
| Entry Number | SXEINS | Numeric (inferred) | -- | Copied to WRKEXM (WXEINS) |
| Exam Model | SXEMDL | Character (inferred) | -- | Copied to WRKEXM (WXEMDL) |

---

### 3.11 Exam Fundamental Flag (SXMECA)

**Purpose:** Per-exam flag file. Chained on the exam number inside VALID to decide
whether an application row passes: when the fundamental flag is 'N', application status
'S' or 'A' passes; otherwise only status 'A' passes. A chain miss skips the row.

> **Gap:** file source is not staged. Fields below are provable from VALID usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXMNUM / chain field | Numeric 6,0 (inferred) | PK (inferred) | The scheduled exam number |
| Fundamental Flag | SXEASF | Character 1 (inferred) | -- | 'N' = not fundamental; widens the status test |
| Application Status | SXESTS | Character 1 (inferred) | -- | 'S'/'A' pass when flag is 'N'; 'A' always passes |

---

### 3.12 Exam Work File (WRKEXM)

**Purpose:** Output file written by VALID on Cmd07. Each passing application row is
copied field-for-field before SXM601CL is called. Downstream consumer: Unable to
determine from source code (SXM601CL not staged).

> **Gap:** file source is not staged. Fields below are the work fields VALID writes.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Application Number | WXEAP# | Numeric (inferred) | From SXEAP# |
| Exam Number | WXNUMB | Numeric (inferred) | From SXNUMB |
| Entry Type | WXTYPE | Character (inferred) | From SXTYPE |
| Grade Number | WXGRDN | Numeric (inferred) | From SXGRDN |
| Entry Number | WXEINS | Numeric (inferred) | From SXEINS |
| Exam Model | WXEMDL | Character (inferred) | From SXEMDL |

---

### 3.13 System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Chained on key 1 at
startup. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Studio Master | SXMSDH -> GMSTD | Many-to-one, read-only | Confirmed | The schedule's studio must exist (Enter chain chains GMSTD; Cmd03 chains SXMSTD). |
| R-002 | Exam Schedule Header | Exam Code Lookup | SXMSDH -> SGMEXML1 | Many-to-one, read-only | Confirmed | The schedule's exam code must exist; no exam-type restriction is applied. |
| R-003 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | The schedule's centre must exist; SGM527 authority check applied. |
| R-004 | Exam Schedule Header | Examiner Master | SDHL3 -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot must reference an existing examiner; clash scan compares slots against same-date other-school rows only. |
| R-005 | Exam Code Lookup | Grade Master Lookup | SGMEXML1 -> GMGRD (GRDL1) | One-to-many, read-only | Confirmed | The keyed grade code must exist and its exam number must equal the scheduled exam. |
| R-006 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '1' dispatches to the teacher master; other types to the contract teacher master. No quit-date check here. |
| R-007 | Examiner Master | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | At least one grade window must cover the exam date and exam. |
| R-008 | Examiner Invigilate Grade | Grade Master | SXMIVG -> GMGRD | Many-to-one, read-only | Confirmed | The grade entry's exam number must equal the scheduled exam number. |
| R-009 | Exam Application List | Grade Master Lookup | SXMEAPL2 -> GMGRD | Many-to-one, read-only | Confirmed | VALID resolves each row's grade number to an exam and requires it to match the scheduled exam. |
| R-010 | Exam Application List | Exam Fundamental Flag | SXMEAPL2 -> SXMECA | Many-to-one, read-only | Confirmed | VALID gates each row on the fundamental flag / application status. |
| R-011 | Exam Application List | Exam Work File | SXMEAPL2 -> WRKEXM | One-to-many, write | Confirmed | VALID copies passing rows field-for-field on Cmd07. |
| R-012 | Exam Code Lookup | Exam Master family | SGMEXML1 -> (exam master) | One-to-one (view) | Inferred | Code-keyed view over the exam master family (not staged; inferred). |
| R-013 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only; no data relationship. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| No same-school clash check | Deliberate per the program header: the teaching teacher usually assesses the candidates, and all candidates take the test at the same time in one studio. Same-school schedule rows are skipped by the clash scan. |
| No time-overlap test | Any other-school same-date row sharing an examiner blocks the entry, even if the times do not overlap. |
| No duplicate-schedule scan | The schedule-key klist (exam + centre + date + studio) is declared but unused; the duplicate-schedule message is never shown. |
| No exam-type restriction | The fundamental-exam test is commented out; any existing exam code is accepted. |
| VALID is live code | Unlike the fundamental module, VALID runs on every Cmd07 and writes WRKEXM; this is the only file write on a live path. |
| Grade/subject chain stops at grade | There is no subject dimension in this module (no subject file is referenced). |
| Expiry-zero convention | Invigilate-grade expiry date zero is treated as 99999999 (no expiry). |
| Type dispatch | Examiner type '1' = teacher; any other type = contract teacher. Name resolution never errors on missing master rows. |
| Dates converted at runtime | Keyed dates are displayed as DD/MM/YYYY (edit word); the clash scan and VALID use YMD/YM numerics via DAT507. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Exam file definitions not staged | SXMSDH, GMSTD, SXMSTD, GMBSE, SGMEXML1, GMGRD, SXMENR, STCMST, SXMTCH, SXMIVG, SXMEAPL2, SXMECA, WRKEXM sources are absent from staging. Full layouts and key definitions cannot be confirmed; fields above are inferred from usage. | Migration risk -- files must be recovered or rebuilt from the live system |
| Accept chain not staged | SXM601CL (Cmd07 target) is not staged; the actual schedule creation and the WRKEXM consumption cannot be re-implemented from staging alone. | The module's end-to-end create flow is incomplete without it |
| Search programs not staged | SXM533 and SXM505 are actively called but their source is unavailable. | Their screens and logic cannot be documented or rebuilt |
| Deliberately absent checks | No same-school clash, no time overlap, no duplicate-schedule scan. Migration must preserve or consciously change this behaviour. | Functional risk if migrated blindly |
| No database-level referential integrity | R-001 to R-013 are application-enforced. | Data integrity risk |
| Shared date utilities | DATE10, DAT507, SGM525, SST510 are external shared programs required for date display, conversion, and validation. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Test Schedule and validation masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM604 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM604 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source SXM604.RPG usage; file sources for exam masters not staged*
*Document standard: Business View v2 | December 2026*