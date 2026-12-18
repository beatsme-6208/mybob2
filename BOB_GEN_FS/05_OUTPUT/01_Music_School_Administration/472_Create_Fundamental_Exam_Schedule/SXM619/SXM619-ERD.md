# Create Fundamental Exam Schedule
## Entity Relationship Diagram (Business View)

> **Module:** Create Fundamental Exam Schedule (SXM619CL / SXM619)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDH, GMSTD, XMSTD, GMBSE, SGMEXML1, GMGRD, SXMSUJ, TBLSTR, SXMENR, STCMST, SXMTCH, SXMIVG, MENUCTL, SXMEAPL2, SXMECA, WRKEXM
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

Sixteen files are referenced by the SXM619 module. The central entity is the **Exam
Schedule Header** (SXMSDH, accessed via record format SDHL3 for the examiner clash scan).
The other files are read-only reference masters used for validation and name resolution.
Three declarations (SXMEAPL2 read, SXMECA read, WRKEXM write) belong to dead code only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH (record format SDHL3) | SCSRC | Date (scan) | Examiner clash scan: non-void rows for the schedule date |
| Exam Studio Master | GMSTD | SCSRC | Studio + school | Studio validation on Enter |
| Exam Studio (search copy) | XMSTD | SCSRC | Studio + school | Cmd03 studio-search existence check |
| Exam Base | GMBSE | SCSRC | Type + base number | Exam-type description; course base number for the fundamental test (must be 104) |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) | Exam code validation; exam number/name resolution |
| Grade Master Lookup | GMGRD (record format GRDL1) | SCSRC | Grade code | Grade validation, grade number/description, exam-match test |
| Exam Subject File | SXMSUJ | SCSRC | Grade number + subject code | Subject validation and description |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Centre validation, centre short name |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner existence, type, real number |
| Teacher Master | STCMST | SCSRC | Teacher number | Teacher examiner name (no quit-date check in this module) |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Non-teacher examiner name |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner number (sequential scan) | Invigilate-grade validity window per examiner |
| Grade Master | GMGRD | SCSRC | Grade number | Resolves the exam number of a grade entry (CHKNER) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Exam Application List | SXMEAPL2 | SCSRC | School + year-month | DEAD CODE: read only inside uncalled subroutine VALID |
| Exam Fundamental Flag | SXMECA | SCSRC | Exam number | DEAD CODE: read only inside uncalled subroutine VALID |
| Exam Work File | WRKEXM | -- | (keyed output) | DEAD CODE: written only inside uncalled subroutine VALID |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Subject-Level Schedule and Validation Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric ExamNumber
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
        numeric BaseNumber PK
        string BaseName
        numeric CourseBaseNumber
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
    EXAM_SUBJECT {
        numeric GradeNumber
        string SubjectCode PK
        string SubjectDescription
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
    GRADE_MASTER_LOOKUP ||--o{ EXAM_SUBJECT : "grade has subjects"
    EXAM_CODE_LOOKUP ||--|| EXAM_MASTER_VIEW : "code view over exam master"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "type 1 is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "other type is contract"
    EXAMINER_MASTER ||--o{ EXAMINER_INVIGILATE_GRADE : "has grade windows"
    EXAMINER_INVIGILATE_GRADE }o--|| GRADE_MASTER_LOOKUP : "grade entry"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

> **Rendering note:** EXAM_MASTER_VIEW is a conceptual placeholder for the exam master
> family behind the SGMEXML1 code lookup. The EXAMINER_MASTER / TEACHER_MASTER and
> CONTRACT_TEACHER_MASTER relationships are application-enforced type dispatch (type '1' =
> teacher, all other types = contract teacher). The GRADE_MASTER_LOOKUP relationships are
> application-level validations, not stored foreign keys.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 Exam Schedule Header (SXMSDH, record format SDHL3)

**Purpose:** The exam schedule records. SXM619 performs one scan: the examiner clash scan
via SXMSDH record format SDHL3 positioned at the schedule date. Rows with status 'V' are
skipped. Start/end times are NOT read by this module.

> **Gap:** the SXMSDH file source is not staged. The fields below are those provable
> from SXM619.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | (not read here) | Numeric 6,0 (inferred) | -- | Not part of this module's scan |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Same-school rows skipped in the clash scan |
| Schedule Date (YMD) | via RTRENR key | Numeric 8,0 | Scan key | Converted from the keyed date via DAT507 |
| Schedule Status | SXSSTS | Character 1 | -- | 'V' = void; void rows skipped |
| Examiner Slot 1 | SXEEM1 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 2 | SXEEM2 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 3 | SXEEM3 | Numeric (inferred) | -- | Cross-school clash test |

---

### 3.2 Exam Studio Master (GMSTD; XMSTD for the search check)

**Purpose:** Register of exam studios. Read-only. GMSTD is chained on Enter (RTRSTD =
school + studio); XMSTD is chained after the Cmd03 search returns.

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Studio Number | STDNO / key field | Numeric 3,0 (inferred) | PK with school (inferred) | The keyed Examination Studio |
| School Number | STRNO / key field | Numeric 3,0 (inferred) | PK with studio (inferred) | The entered centre |
| Studio Description | SXIDSC | Character (inferred) | -- | Displayed as STDDSC (Cmd03 path) |

---

### 3.3 Exam Base (GMBSE)

**Purpose:** Exam base/type register. Chained on Enter via RTRBSE to resolve the
exam-type description and to supply the course base number for the fundamental test.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type | SXITYP (key field) | Character/numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Number | SBASE (key field) | Numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Name | SGBSNM | Character (inferred) | -- | Resolved into the exam-type display field |
| Course Base Number | SGBNUM | Numeric (inferred) | -- | Must equal 104 for the fundamental exam (ERR,29 otherwise) |

---

### 3.4 Exam Code Lookup (SGMEXML1)

**Purpose:** Code-keyed view over the exam master family. Chained on the keyed exam code
to validate it and resolve the exam number and name.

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
match.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | GCODE / chain field | Character 8 (inferred) | PK (inferred) | The keyed Examination Grade |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the scheduled exam number (ERR,32) |
| Grade Number | SXMGNU | Numeric (inferred) | -- | Stored as GRDNO; passed to Cmd08 and SXM621CL |
| Grade Description | SXMGDS | Character (inferred) | -- | Displayed as GRDDSC |

---

### 3.6 Exam Subject File (SXMSUJ)

**Purpose:** Subject register keyed by grade number + subject code. Used by CHKSUJ and the
Cmd08 subject search.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | GRDNO / KEYSUB field 1 | Numeric (inferred) | PK part (inferred) | From the validated grade |
| Subject Code | SUBJET / KEYSUB field 2 | Character 8 (inferred) | PK part (inferred) | The keyed/searched Subject To Schedule |
| Subject Description | SXSDSC | Character (inferred) | -- | Displayed as SUBDSC |

---

### 3.7 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read-only. Centre validation
and short-name display.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The Examination Centre on the screen |
| Store Name | STRNAM | Character 30 | -- | Not displayed by this module |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name (CTRNAME) |

---

### 3.8 Examiner Master (SXMENR)

**Purpose:** Register of examiners. Read-only. Chained for each keyed examiner.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | EN1/EN2 / chain field | Numeric 8,0 (inferred) | PK (inferred) | The keyed examiner number |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/EXMN2 |
| Examiner Type | SXETTY | Character 1 | -- | '1' = teacher, else contract teacher |

---

### 3.9 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

**Purpose:** Name sources for examiner display, dispatched by examiner type. SST508
formats the name from the three name parts. No quit-date check in this module.

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | EXMN1 / chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result TNAME (40) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for non-type-1 examiners |

---

### 3.10 Examiner Invigilate Grade (SXMIVG)

**Purpose:** Per-examiner invigilate-grade validity window. Scanned sequentially per
examiner (SETLL/READE).

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | NER# / chain field | Numeric 8,0 (inferred) | Scan key | SETLL/READE per examiner |
| Grade Exam Number | SXIGNU | Numeric (inferred) | -- | Chained to the Grade Master |
| Valid From Date | SXISDT | Numeric 8,0 (inferred) | -- | Exam date must be >= this |
| Valid To Date | SXIEDT | Numeric 8,0 (inferred) | -- | Exam date must be <= this; zero treated as 99999999 |

---

### 3.11 System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Chained on key 1 at startup.
Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

### 3.12 Dead-Code Entities: SXMEAPL2, SXMECA, WRKEXM

**Purpose:** The VALID subroutine reads SXMEAPL2 (exam applications for the grade/exam),
chains GMGRD for the exam match, branches on SXMECA (fundamental-flag field SXEASF and
application status SXESTS), and writes WRKEXM -- but the only call site ("EXSR VALID") is
commented out at line 723. No live behaviour involves any of these files.

> **Gap:** layouts are not staged. Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Studio Master | SXMSDH -> GMSTD | Many-to-one, read-only | Confirmed | The schedule's studio must exist (Enter chain chains GMSTD; Cmd03 chains XMSTD). |
| R-002 | Exam Schedule Header | Exam Code Lookup | SXMSDH -> SGMEXML1 | Many-to-one, read-only | Confirmed | The schedule's exam code must exist and be the fundamental exam (course base 104). |
| R-003 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | The schedule's centre must exist; SGM527 authority check applied. |
| R-004 | Exam Schedule Header | Examiner Master | SDHL3 -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot must reference an existing examiner; clash scan compares slots against same-date other-school rows. |
| R-005 | Exam Code Lookup | Grade Master Lookup | SGMEXML1 -> GMGRD (GRDL1) | One-to-many, read-only | Confirmed | The keyed grade code must exist and its exam number must equal the scheduled exam. |
| R-006 | Grade Master Lookup | Exam Subject File | GMGRD -> SXMSUJ | One-to-many, read-only | Confirmed | The subject must exist for the validated grade number. |
| R-007 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '1' dispatches to the teacher master; other types to the contract teacher master. No quit-date check here. |
| R-008 | Examiner Master | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | At least one grade window must cover the exam date and exam. |
| R-009 | Examiner Invigilate Grade | Grade Master | SXMIVG -> GMGRD | Many-to-one, read-only | Confirmed | The grade entry's exam number must equal the scheduled exam number. |
| R-010 | Exam Code Lookup | Exam Master family | SGMEXML1 -> (exam master) | One-to-one (view) | Inferred | Code-keyed view over the exam master family (not staged; inferred). |
| R-011 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only; no data relationship. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| One scan only | The single schedule scan (SXMSDH/SDHL3 by date) is for the examiner clash check; there is NO duplicate-schedule scan (unlike SXM544) and NO time-overlap test. |
| Status-gated rows | Schedule rows with status 'V' (void) are ignored by the clash scan. Other status values are not interpreted: Unable to determine from source code. |
| Fundamental gate | The exam's course base number must equal the literal 104; any other exam is rejected with ERR,29. |
| Grade/subject chain | Grade code -> grade number -> subject code; each step validates against its master before the next runs. |
| Expiry-zero convention | Invigilate-grade expiry date zero is treated as 99999999 (no expiry). |
| Type dispatch | Examiner type '1' = teacher; any other type = contract teacher. Name resolution never errors on missing master rows. |
| No writes on live paths | The only write statement (WRITE WRKEXM) sits in dead code; SXM619 stores nothing. Persistence is delegated to SXM621CL (not staged). |
| Dates converted at runtime | Keyed dates are displayed as DD/MM/YYYY (edit word); the clash scan uses YMD numerics via DAT507. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Exam file definitions not staged | SXMSDH, GMSTD, XMSTD, GMBSE, SGMEXML1, GMGRD, SXMSUJ, SXMENR, STCMST, SXMTCH, SXMIVG sources are absent from staging. Full layouts and key definitions cannot be confirmed; fields above are inferred from usage. | Migration risk -- files must be recovered or rebuilt from the live system |
| Accept chain not staged | SXM621CL (Cmd07 target) is not staged; the actual schedule creation/grouping cannot be re-implemented from staging alone. | The module's end-to-end create flow is incomplete without it |
| Search programs not staged | SXM533, SXM505, SXM620 are actively called but their source is unavailable. | Their screens and logic cannot be documented or rebuilt |
| No duplicate-schedule / time-overlap logic | This module's clash check is date-only; behaviour differs from SXM544. Migration must decide whether to align them. | Functional risk |
| No database-level referential integrity | R-001 to R-009 are application-enforced. | Data integrity risk |
| Dead-code entities | SXMEAPL2 / SXMECA / WRKEXM references exist but are unreachable; migration should confirm they can be dropped. | Low risk; cleanup opportunity |
| Shared date utilities | DATE10, DAT507, SGM525, SST510 are external shared programs required for date display, conversion, and validation. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Subject-Level Schedule and validation masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM619 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM619 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source SXM619.RPG usage; file sources for exam masters not staged*
*Document standard: Business View v2 | December 2026*