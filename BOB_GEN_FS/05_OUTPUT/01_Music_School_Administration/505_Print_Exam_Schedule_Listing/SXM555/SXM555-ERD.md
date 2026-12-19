# Print_Exam_Schedule_Listing
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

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

| Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Schedule | SXMSDH | Batch number (SXSBCH) | Central -- one record per examination schedule batch; the selection key of the whole module |
| Exam Schedule Detail | SXMSDD | Batch-based ordering (inferred) | Candidate slots of a batch; printed one line each by the report |
| Examiner Enrolment | SXMENR | Slot reference (SXEEMn) | Resolves each of the three examiner slots to examiner number and type |
| Exam Application | SXMEAP | Application number (SXDAP#) | Resolves a schedule line to the candidate's type and number |
| Examination | SGMEXM | Internal exam number | Exam code and name for the screen and report header |
| Grade Master | SGMGRD | Grade number | Grade name on the report |
| School/Store | TBLSTR | School number (STRNUM) | Centre number and short name |
| Student | SSTMST | Student number | Candidate name when the application type is '1' |
| Candidate | SXMCAN | Candidate number | Candidate name for other application types |
| Teacher | STCMST | Teacher number | Examiner name for types other than '0' |
| Teaching Teacher | SXMTCH | Teacher number | Examiner name for type '0' |
| School User | SCHUSR | User number | Creator and updater names on the screen |
| User School Access | SCHUAL | User number + School number | Original (commented-out) authority path, 07/03/2012 |
| Code Table | TBLFLD | Field name + Code | Batch status description (field 'SXSSTS') |
| System Control | MENUCTL | (none; positional) | Screen and report header text |

---

## 2. ERD Diagrams

### 2.1 Entity Relationship Diagram (fig4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE {
        numeric BatchNumber PK
        numeric SchoolNumber FK
        date ExamDate
        numeric StudioNumber
        numeric ExamNumber FK
        time ScheduleStart
        time ScheduleEnd
        time TeaBreak1Start
        time TeaBreak1End
        time LunchStart
        time LunchEnd
        time TeaBreak2Start
        time TeaBreak2End
        char Status
        numeric ExaminerSlot1 FK
        numeric ExaminerSlot2 FK
        numeric ExaminerSlot3 FK
        numeric CreatedBy FK
        numeric UpdatedBy FK
    }
    EXAM_SCHEDULE_DETAIL {
        numeric BatchNumber FK
        numeric Sequence
        numeric ApplicationNumber FK
        numeric CandidateNumber FK
        char CandidateType
        numeric GradeNumber FK
        time SlotStart
        time SlotEnd
        string InstrumentModel
        char Status
    }
    EXAM_ENROLLMENT {
        numeric SlotReference PK
        numeric ExaminerNumber FK
        char ExaminerType
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber PK
        char CandidateType
        numeric CandidateNumber FK
    }
    EXAMINATION {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        string GradeName
    }
    SCHOOL_STORE {
        numeric SchoolNumber PK
        string SchoolName
        string ShortName
    }
    STUDENT {
        numeric StudentNumber PK
        string StudentName
    }
    CANDIDATE {
        numeric CandidateNumber PK
        string CandidateName
    }
    TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    TEACHING_TEACHER {
        numeric TeacherNumber PK
        string TeacherName
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber PK
        numeric SchoolNumber PK
        numeric AccessLevel
        char DefaultFlag
    }
    CODE_TABLE {
        string FieldName PK
        char CodeValue PK
        string Description
    }
    SYSTEM_CONTROL {
        string SystemName
        string ScreenTitle
    }
    EXAM_SCHEDULE ||--o{ EXAM_SCHEDULE_DETAIL : "contains candidate slots"
    EXAM_SCHEDULE }o--|| EXAMINATION : "sits examination"
    EXAM_SCHEDULE }o--|| SCHOOL_STORE : "held at school"
    EXAM_SCHEDULE }o--o| EXAM_ENROLLMENT : "examiner slots resolved"
    EXAM_SCHEDULE }o--o| CODE_TABLE : "status described by"
    EXAM_SCHEDULE }o--o| SCHOOL_USER : "created and updated by"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "applies under"
    EXAM_SCHEDULE_DETAIL }o--|| GRADE_MASTER : "sits grade"
    EXAM_APPLICATION }o--o| STUDENT : "student when type 1"
    EXAM_APPLICATION }o--o| CANDIDATE : "candidate for other types"
    EXAM_ENROLLMENT }o--o| TEACHING_TEACHER : "examiner of type 0"
    EXAM_ENROLLMENT }o--o| TEACHER : "examiner of other types"
    USER_SCHOOL_ACCESS }o--|| SCHOOL_STORE : "grants access to"
```

---

## 3. Entity Definitions

Field-level detail below is limited to fields provable from the staged program sources
(SXM555.RPG, SXM556.RPG, SXM555FM.DSPF, SXM556RP.PRTF) because the physical file
definitions for most files are not staged.

### 3.1 Exam Schedule (SXMSDH)

> **Gap:** file definition not staged. Fields below are provable from SXM555.RPG (GETREC
> subroutine) and SXM556.RPG (PRTDTA) usage.

| Field | Business meaning | Notes |
|---|---|---|
| BatchNumber (SXSBCH) | Examination schedule batch number (8 digits) | Selection key of the module; CHAIN/SETLL/SETGT/READ key in SXM555; SETLL key in SXM556 |
| SchoolNumber (SXSSTR) | Centre / school number | CHAIN TBLSTR for the short name (screen and report) |
| ExamDate (SXSDTE) | Exam date | Stored YMD, converted to DMY for display (DAT507) |
| StudioNumber (SXSSTD) | Studio number | Screen row 5, report header |
| ExamNumber (SXEXMN) | Internal exam number | CHAIN SGMEXM for code and name |
| ScheduleStart (SXSSTI) | Schedule start time | Screen row 8 |
| ScheduleEnd (SXSETI) | Schedule end time | Screen row 8 |
| TeaBreak1 (SXEB1S / SXEB1E) | Tea break 1 start and end time | Screen row 9; report break-line condition |
| Lunch (SXELCS / SXELCE) | Lunch break start and end time | Screen row 10; report break-line condition |
| TeaBreak2 (SXEB2S / SXEB2E) | Tea break 2 start and end time | Screen row 11; report break-line condition |
| Status (SXSSTS) | Batch status code | CHAIN TBLFLD on field 'SXSSTS'; printed highlighted with a double-asterisk prefix |
| ExaminerSlot1..3 (SXEEM1 / SXEEM2 / SXEEM3) | Examiner slot references | CHAIN SXMENR for number and type |
| CreatedBy (SXHCID) / CreatedTime (SXHCTI) / CreatedDate (SXHCDT) | Audit creation | Name via CHAIN SCHUSR |
| UpdatedBy (SXHUID) / UpdatedTime (SXHUTI) / UpdatedDate (SXHUDT) | Audit update | Name via CHAIN SCHUSR |

### 3.2 Exam Schedule Detail (SXMSDD)

> **Gap:** file definition not staged; the key layout is not confirmable. The report
> positions with SETLL on the batch number and reads sequentially to end of file, so the
> ordering is inferred to start with the batch number.

| Field | Business meaning | Notes |
|---|---|---|
| (batch key) | Batch number | SETLL key in SXM556 (value ES#) |
| Sequence (SXDSEQ) | S/n on the report | 3 digits |
| ApplicationNumber (SXDAP#) | Exam application reference | CHAIN SXMEAP |
| CandidateNumber (SXNUMB) | Candidate / student number | CHAIN SSTMST or SXMCAN per application type |
| CandidateType (SXTYPE) | Application type flag | '1' -> Student Master, other -> Candidate Master |
| GradeNumber (SXDGRD) | Exam grade number | CHAIN SGMGRD |
| SlotStart (SXDSTI) | Candidate slot start time | Compared with break end times for break lines |
| SlotEnd (SXDETI) | Candidate slot end time | Printed on the report |
| InstrumentModel (SXDMDL) | Instrument model (15 characters) | Printed on the report |
| Status (SXDSTS) | Schedule line status | 'V' (voided) lines are skipped by the report |

### 3.3 Examiner Enrolment (SXMENR)

> **Gap:** file definition not staged. Provable fields: slot reference (SXEEMn lookup),
> examiner number (SXRTNU), examiner type (SXETTY). Type '0' resolves through the
> Teaching Teacher Master, any other type through the Teacher Master (SXM555.RPG lines
> 268-295, SXM556.RPG lines 129-153). Business meaning of the type codes beyond
> '0'/other: Unable to determine from source code.

### 3.4 Exam Application (SXMEAP)

> **Gap:** file definition not staged. Provable fields: application number (SXDAP#
> lookup), candidate type (SXTYPE), candidate number (SXNUMB). SXM556.RPG lines 249-280.

### 3.5 Examination (SGMEXM)

> **Gap:** file definition not staged. Provable fields: exam number (lookup), exam code
> (SXMSNM), exam name (SXMNAM). Read-only; resolved on the screen (SXM555) and in the
> report header (SXM556); blanks if not found.

### 3.6 Grade Master (SGMGRD)

> **Gap:** file definition not staged. Provable fields: grade number (SXDGRD lookup),
> grade name (SXMGNM). Read-only; blank grade name if not found.

### 3.7 School/Store (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf` (staged; MMSRC).

| Field | Type | Business meaning |
|---|---|---|
| SchoolNumber (STRNUM) | Numeric 3,0 | Primary key |
| SchoolName (STRNAM) | Character 30 | Full name (not used by this module) |
| ShortName (STSHRT) | Character 8 | Centre short name on the screen (row 4) and the report header |

### 3.8 Student (SSTMST)

> **Gap:** file definition not staged. Provable fields: student number (SXNUMB lookup),
> three name components (SSFNAM, SSLNAM, SSONAM) concatenated by SST508 into a 40-character
> display name. Used when the application type is '1'.

### 3.9 Candidate (SXMCAN)

> **Gap:** file definition not staged. Provable fields: candidate number (SXNUMB lookup),
> three name components (SXCFNA, SXCLNA, SXCONA) concatenated by SST508 into a 40-character
> display name. Used for application types other than '1'. Address fields were widened
> from 30 to 40 characters on 14 Feb 2011 (SXM556 header).

### 3.10 Teacher (STCMST)

Source: `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf` (staged in
another module folder). Provable fields used here: teacher number (SXRTNU lookup), three
name components (STFNAM, STLNAM, STONAM) concatenated by SST508. Used for examiner types
other than '0'.

### 3.11 Teaching Teacher (SXMTCH)

> **Gap:** file definition not staged. Provable fields: teacher number (SXRTNU lookup),
> three name components (SXFNAM, SXLNAM, SXONAM) concatenated by SST508. Used for
> examiner type '0'. Address fields were widened from 30 to 40 characters on 18 Feb 2011
> (SXM556 header).

### 3.12 School User (SCHUSR)

> **Gap:** file definition not staged. Provable fields: user number (SXHCID / SXHUID
> lookup), user name (SCHNAM). Names left blank on lookup failure.

### 3.13 User School Access (SCHUAL)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUAL.pf` (staged). Used by the original
(07/03/2012) per-school authority check; the chain and the SGM527 call are commented out
in the staged source.

| Field | Type | Business meaning |
|---|---|---|
| UserNumber (SCHNUM) | Numeric 5,0 | PK part 1 |
| SchoolNumber (STRNUM) | Numeric 3,0 | PK part 2 |
| UserAccessLevel (SCHALN) | Numeric 1,0 | Access level per school |
| DefaultFlag (SCHDFS) | Character 1 | Default flag |

### 3.14 Code Table (TBLFLD)

Source: MMSRC (staged per repository inventory). Two-part key: field name (FLD1) + code
value (FLD2), with description TBLDSC. This module looks up field name 'SXSSTS' with the
batch status code to display/print the status description.

### 3.15 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| SystemNameCentred (CTLCTR) | Character 40 | Centred system name in screen and report headers |
| ScreenTitle (CTLSCR) | Character 78 | Screen footer title |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys.

| ID | From | To | Type | Status | Description |
|---|---|---|---|---|---|
| R-001 | Exam Schedule | Exam Schedule Detail | One-to-many | Confirmed | The report SETLLs the detail file on the batch number and prints the lines; the batch number is the logical parent. |
| R-002 | Exam Schedule Detail | Exam Application | Many-to-one | Confirmed | Each schedule line carries an application number; SXM556 chains SXMEAP on it (blank name on failure). |
| R-003 | Exam Application | Student | Conditional one-to-one | Confirmed | SXM556 uses the Student Master when the application type is '1'. |
| R-004 | Exam Application | Candidate | Conditional one-to-one | Confirmed | SXM556 uses the Candidate Master for application types other than '1'. |
| R-005 | Exam Schedule | Examination | Many-to-one | Confirmed | The internal exam number is resolved to code and name on the screen and in the report header. |
| R-006 | Exam Schedule | School/Store | Many-to-one | Confirmed | The centre number is resolved to a short name on the screen and in the report header; blank on lookup failure. |
| R-007 | Exam Schedule Detail | Grade Master | Many-to-one | Confirmed | The grade number is resolved to a grade name on the report; blank on lookup failure. |
| R-008 | Exam Schedule | Examiner Enrolment | One-to-many (3 slots) | Confirmed | Each schedule header carries up to three examiner slot references, each chained to SXMENR for number and type. |
| R-009 | Examiner Enrolment | Teaching Teacher | Conditional many-to-one | Confirmed | Examiner type '0' resolves the name through SXMTCH (SXM555 and SXM556 agree). |
| R-010 | Examiner Enrolment | Teacher | Conditional many-to-one | Confirmed | Any other examiner type resolves the name through STCMST. |
| R-011 | Exam Schedule | School User | Many-to-one (x2) | Confirmed | Creator and updater user numbers are resolved to names on the screen; blanks on failure. |
| R-012 | Exam Schedule | Code Table | Many-to-one | Confirmed | Status code described via TBLFLD field 'SXSSTS'; the report prints the description prefixed with two asterisks. |
| R-013 | User School Access | School/Store | Many-to-one | Confirmed | Original authority reference (SCHUAL chain commented out in staged source, 07/03/2012). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only module | No file is written except the printer file SXM556RP; SXM555 and SXM556 are all input-only against the database. |
| Batch as the unit of work | The whole module -- screen, validation, detail view, and report -- is keyed on one Examination Schedule Batch number. |
| Two-level schedule | The schedule is a header (SXMSDH: one per batch) plus detail lines (SXMSDD: one per candidate slot); the report prints the header once and the detail in file order. |
| Voided lines hidden | Detail lines with status 'V' are skipped by the report (02/03/2002 change); they do not appear on the printed listing. |
| Breaks anchored to slot start | A break line is printed before the schedule line whose start time equals the break's end time; breaks not matched by any slot are not printed. |
| Name registers by type flag | Two different type flags drive name resolution: examiner type ('0' -> Teaching Teacher, other -> Teacher) and application type ('1' -> Student, other -> Candidate). |
| All lookups degrade to blanks | Every master lookup that fails leaves the dependent field blank rather than raising an error, except the batch itself (ERR,1/ERR,2). |
| No period or batch stop in the detail scan | SXM556 positions by batch and reads to end of file without a per-record batch re-check; selectivity depends on the (unstaged) SXMSDD key layout. |
| MENUCTL positional access | No key field; chained on key 1 for the centred system name. |
| Authority path partly commented | The 07/03/2012 per-school authority check has its SCHUAL chain and SGM527 call commented out while the active test on OUTCDA remains; OUTCDA is never assigned in the staged source. |

---

## 6. Known Gaps and Migration Notes

| # | Item | Migration note |
|---|---|---|
| 1 | SXMSDH / SXMSDD / SXMENR / SXMEAP / SGMEXM / SGMGRD / SSTMST / SXMCAN / SCHUSR / SXMTCH definitions not staged | Obtain file sources to confirm keys, especially the SXMSDD batch key (the report scan relies on it). |
| 2 | SXM542 not staged | The detail view entity (candidate slots as displayed) is documented only from the call interface. |
| 3 | OUTCDA never assigned / undeclared in staged SXM555 | Confirm the live member's authority logic before migrating the security model. |
| 4 | Examiner 2 name defect in SXM555 (type '0' writes to examiner 1) | Fix in the screen program; the report program has the correct pattern. |
| 5 | SXMSDD scan has no per-record batch re-check | Add an explicit batch filter in the modern report query. |
| 6 | SXM556 prints only the footer for a missing batch | Add a user-visible message or job log entry in the modern job. |
| 7 | Indicators 88/89 dual use (rollup keys + SCHUSR chain status) in SXM555 | Not a migration blocker, but remove the reuse in any rewrite. |
| 8 | SXM556CL legacy wrapper ("TO BE DELETED AWAY") with SPM739 program name 'SPM589' | Decide keep/remove; confirm the intended printer option program name. |

---

## 7. Diagram File Index

| Figure | File | Description | Status |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | Entity relationship diagram (section 2.1) | to be rendered separately (mermaid source in section 2.1) |

Figures 1-3 (process flow, component dependency, call hierarchy) are embedded in the
Complete Functional Specification document for this module.

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Business View v2: menu-name title, business-term entity names, mermaid-only diagram |
