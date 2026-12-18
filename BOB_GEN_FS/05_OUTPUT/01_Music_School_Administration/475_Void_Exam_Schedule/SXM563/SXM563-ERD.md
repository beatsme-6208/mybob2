# Void Exam Schedule
## Entity Relationship Diagram (Business View)

> **Module:** Void Exam Schedule (SXM563CL / SXM563)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDH, SXMSDD, SXMEAP, SXMESJ, SXMECA, SGMEXM, SXMENR, STCMST,
> SXMTCH, SCHUSR, TBLSTR, TBLFLD, MENUCTL (commented out: SCHUAL)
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

Thirteen files are live in the SXM563 module. The central entity is the **Exam Schedule
Header** (SXMSDH), the batch record keyed by the Examination Batch#. Unlike the review
modules, this module UPDATES four files on the void path: the header (status 'V'), the
**Exam Schedule Detail** rows (SXMSDD, status 'V'), the **Exam Application** records
(SXMEAP, status 'A'), and the **Exam Session** rows (SXMESJ, scheduled date/time fields
zeroed). The remaining files are read-only references for display resolution and the
fundamental-exam gate.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH | SCSRC | Batch number | Retrieved on Enter; status set to 'V' on Confirm Void (UPDATE) |
| Exam Schedule Detail | SXMSDD | SCSRC | Batch number (scan) | 'C'-status scan blocks void; non-'V' rows set to 'V' (UPDATE) |
| Exam Application | SXMEAP | SCSRC | Application number | Status reset to 'A' with audit stamps (UPDATE) |
| Exam Session | SXMESJ | SCSRC | Application number (scan) | Scheduled date/time fields zeroed; batch/studio fields zeroed when batch matches (UPDATE) |
| Exam Fundamental Flag | SXMECA | SCSRC | Exam number | Gate: flag 'N' refuses the void |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam code and name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | Centre short name (blank on miss) |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner real number and type per slot |
| Teacher Master | STCMST | SCSRC | Teacher number | Name source for non-'0' examiner types |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Name source for '0' examiner types |
| Schedule User | SCHUSR | SCSRC | User ID | Creation/update user names (audit trail) |
| Field Lookup | TBLFLD | MMSRC | Field name + value | Batch status description (keyed 'SXSSTS' + status) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Store User Access (commented) | SCHUAL | -- | -- | Declared as comment only (08032F); replaced by SGM527 |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Void Cascade Across Schedule, Detail, Application, and Session

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric BatchNumber PK
        numeric SchoolNumber
        numeric ScheduleYMD
        numeric StudioNumber
        numeric ExamNumber
        numeric StartTime
        numeric EndTime
        string ScheduleStatus
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
        numeric CreatedBy
        numeric UpdatedBy
    }
    EXAM_SCHEDULE_DETAIL {
        numeric BatchNumber
        string DetailStatus
        numeric ApplicationNumber
        numeric VoidDate
        numeric VoidTime
        numeric VoidUser
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber PK
        string ApplicationStatus
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateUser
    }
    EXAM_SESSION {
        numeric ApplicationNumber
        numeric ScheduledDate
        numeric ScheduledTime
        numeric StudioNumber
        numeric BatchNumber
        numeric UpdateDate
        numeric UpdateTime
        numeric UpdateUser
    }
    EXAM_FUNDAMENTAL_FLAG {
        numeric ExamNumber PK
        string FundamentalFlag
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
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
    SCHEDULE_USER {
        string UserID PK
        string UserName
    }
    FIELD_LOOKUP {
        string FieldName
        string FieldValue
        string FieldDescription
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "batch has detail rows"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--|| FIELD_LOOKUP : "status described by"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "created by user"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "updated by user"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_FUNDAMENTAL_FLAG : "fundamental gate"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "links application"
    EXAM_APPLICATION ||--o{ EXAM_SESSION : "application has sessions"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "non zero type is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "type zero is contract"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

> **Rendering note:** the void cascade flows header -> detail -> application -> session.
> The EXAMINER_MASTER relationships reflect this module's inverted type test (type '0' =
> contract teacher). All relationships are application-enforced, not stored foreign keys.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Schedule Header (SXMSDH)

**Purpose:** The exam schedule batch records. Chained on the Examination Batch# for
retrieval; UPDATED on Confirm Void (status 'V' + audit stamps). Also scanned in the
Cmd02/roll-key batch-resolution paths.

> **Gap:** the SXMSDH file source is not staged. Fields below are provable from SXM563.RPG
> usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | ES# / SXSBCH | Numeric 8,0 (inferred) | Chain key | The keyed Examination Batch# |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Used by the SGM527 authority check |
| Schedule Date (YMD) | SXSDTE | Numeric 8,0 (inferred) | -- | Display conversion via DAT507 |
| Studio Number | SXSSTD | Numeric 3,0 (inferred) | -- | -- |
| Exam Number | SXEXMN | Numeric 6,0 (inferred) | -- | Chained to SGMEXM and SXMECA |
| Schedule Start/End Time | SXSSTI / SXSETI | Numeric 4,0 (inferred) | -- | -- |
| Tea Break 1 / Lunch / Tea Break 2 | SXEB1S/E, SXELCS/E, SXEB2S/E | Numeric 4,0 (inferred) | -- | -- |
| Schedule Status | SXSSTS | Character 1 | -- | Must be 'S' to void; set to 'V' by the void |
| Examiner Slots 1-3 | SXEEM1/2/3 | Numeric 8,0 (inferred) | -- | -- |
| Created By/Time/Date | SXHCID / SXHCTI / SXHCDT | Numeric (inferred) | -- | Audit display |
| Updated By/Time/Date | SXHUID / SXHUTI / SXHUDT | Numeric (inferred) | -- | Stamped by the void |

---

### 3.2 Exam Schedule Detail (SXMSDD)

**Purpose:** Per-batch schedule detail rows. Scanned by batch number: any row in status
'C' blocks the void; all non-'V' rows are updated to 'V' with void stamps on Confirm
Void.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | ES# / scan key | Numeric 8,0 (inferred) | Scan key | SETLL/READE per batch |
| Detail Status | SXDSTS | Character 1 (inferred) | -- | 'C' blocks the void; set to 'V' by the void |
| Application Number | SXDAP# | Numeric (inferred) | -- | Links to the Exam Application |
| Void Date / Time / User | SXDUDT / SXDUTI / SXDUID | Numeric (inferred) | -- | Stamped on void |

---

### 3.3 Exam Application (SXMEAP)

**Purpose:** Exam application records. Chained by the detail row's application number;
on void, a non-'A' status is reset to 'A' with update stamps.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SXDAP# / chain field | Numeric (inferred) | PK (inferred) | From the detail row |
| Application Status | SXESTS | Character 1 (inferred) | -- | Reset to 'A' by the void |
| Update Date / Time / User | SXEUDT / SXEUTI / SXEUID | Numeric (inferred) | -- | Stamped on void |

---

### 3.4 Exam Session (SXMESJ)

**Purpose:** Exam session rows scanned per application number. On void, each row's
scheduled date/time fields are zeroed, update stamps are set, and -- when the row's batch
field matches the voided batch -- its studio and batch fields are also zeroed. (Studio
and batch fields were added 15 Oct 2009 per the program header.)

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Application Number | SXDAP# / scan key | Numeric (inferred) | Scan key | SETLL/READE per application |
| Scheduled Date / Time fields | SXSSDT / SXSSSD / SXSSED | Numeric (inferred) | -- | Zeroed by the void (exact meaning: Unable to determine from source code) |
| Update Date / Time / User | SXSUDT / SXSUTI / SXSUID | Numeric (inferred) | -- | Stamped on void |
| Batch Number | SXSBT# | Numeric (inferred) | -- | Zeroed when it equals the voided batch |
| Studio Number | SXSTD# | Numeric (inferred) | -- | Zeroed when the batch matches |

---

### 3.5 Exam Fundamental Flag (SXMECA)

**Purpose:** Per-exam flag file. Chained on the scheduled exam number as the fundamental
gate: when the record is found and the fundamental flag equals 'N', the void is refused.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | EXMNUM / chain field | Numeric 6,0 (inferred) | PK (inferred) | The scheduled exam |
| Fundamental Flag | SXEASF | Character 1 (inferred) | -- | 'N' refuses the void (message text: fundamental exam) |

---

### 3.6 Exam Master (SGMEXM)

**Purpose:** Exam master keyed by exam number. Read-only. Resolves the exam code and
name for display.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | chain field | Numeric 6,0 (inferred) | PK (inferred) | From the schedule record |
| Exam Code | SXMSNM | Character (inferred) | -- | Displayed as EXAM |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

---

### 3.7 School Master (TBLSTR)

**Purpose:** JDA Store Table. Read-only. Centre short name; blank on miss (no 'Licencee'
fallback here, unlike SXM639).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The batch's school |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name |

---

### 3.8 Examiner Master (SXMENR), Teacher Master (STCMST), Contract Teacher Master (SXMTCH)

**Purpose:** Examiner resolution and name display. Type '0' = contract teacher; any other
type = teacher (inverted vs create modules). SST508 formats names. Definitions not
staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | chain field | Numeric 8,0 (inferred) | PK (inferred) | From the schedule record |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '0' = contract teacher; else teacher |
| Name parts | STFNAM/STLNAM/STONAM; SXFNAM/SXLNAM/SXONAM | Character 12/16/16 | -- | SST508 inputs; result SNAME (40) |

---

### 3.9 Schedule User (SCHUSR) and Field Lookup (TBLFLD)

**Purpose:** SCHUSR resolves created/updated user IDs to names. TBLFLD resolves the batch
status description (keyed 'SXSSTS' + status). Definitions not staged; TBLFLD available in
MMSRC per project dependency rules.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User ID | chain field | Character/numeric (inferred) | PK (inferred) | SCHUSR |
| User Name | SCHNAM | Character (inferred) | -- | CRENAM / UPDNAM |
| Field Name / Value | FLD1 / FLD2 | Character 6 | PK parts (inferred) | TBLFLD; literal 'SXSSTS' + status |
| Field Description | TBLDSC | Character (inferred) | -- | STSDSC |

---

### 3.10 System Control (MENUCTL)

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line (row 21) |

---

## 4. Relationship Descriptions

The display relationships are application-enforced read-only resolutions; the void
cascade relationships are live updates. No database-level foreign keys.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Schedule Detail | SXMSDH -> SXMSDD | One-to-many | Confirmed | Detail rows scanned per batch; 'C' rows block void; non-'V' rows voided. |
| R-002 | Exam Schedule Detail | Exam Application | SXMSDD -> SXMEAP | Many-to-one | Confirmed | Each detail row's application number chains the application; status reset to 'A' on void. |
| R-003 | Exam Application | Exam Session | SXMEAP -> SXMESJ | One-to-many | Confirmed | Session rows scanned per application; scheduled fields zeroed on void. |
| R-004 | Exam Schedule Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, read-only | Confirmed | Exam code/name resolved. |
| R-005 | Exam Schedule Header | Exam Fundamental Flag | SXMSDH -> SXMECA | Many-to-one, read-only | Confirmed | Fundamental gate on the scheduled exam. |
| R-006 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | Centre short name; school drives the SGM527 check. |
| R-007 | Exam Schedule Header | Examiner Master | SXMSDH -> SXMENR | Many-to-many via examiner slots | Confirmed | Slot real numbers/types resolved. |
| R-008 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '0' = contract teacher; else teacher (inverted test). |
| R-009 | Exam Schedule Header | Field Lookup | SXMSDH -> TBLFLD | Many-to-one, read-only | Confirmed | Status description resolved. |
| R-010 | Exam Schedule Header | Schedule User | SXMSDH -> SCHUSR | Many-to-one, read-only (x2) | Confirmed | Created/updated names resolved. |
| R-011 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Four-file void cascade | Header 'V', detail 'V', application 'A', session scheduled fields zeroed -- all stamped with current date/time/user. |
| Idempotent detail void | Detail rows already 'V' are skipped; applications already 'A' are skipped. |
| Five void gates | Existence, no 'C' detail, SGM527 authority, header status 'S', fundamental flag not 'N'. |
| Void ends the program | After the cascade the program exits (SETON LR); no confirmation redisplay. |
| Inverted type test | Type '0' = contract teacher here (create modules: type '1' = teacher). |
| No writes elsewhere | All writes occur only inside the Cmd07 branch. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| File definitions not staged | SXMSDH, SXMSDD, SXMEAP, SXMESJ, SXMECA, SGMEXM, SXMENR, STCMST, SXMTCH, SCHUSR, TBLSTR, TBLFLD sources are absent from staging. Fields above are inferred from usage. | Migration risk -- files must be recovered or rebuilt from the live system |
| SXM558 / SXM542 not staged | The batch search and display-only detail view are undocumented. | Search/view flows cannot be rebuilt |
| Status-code semantics | 'C' (detail blocks void), 'S' (header modifiable), 'V' (void), 'A' (application reset) are inferred from usage and message text only. | Migration must confirm code tables |
| Fundamental flag semantics | Flag 'N' refuses the void per the message text; the source comment is stale. | Security/functional review item |
| Examiner name defect | Slot 2 contract-teacher name moved to slot 1 field (line 437). | Display defect; fix before migration |
| Commented-out declaration | SCHUAL (08032F) removed; SGM527 is the sole authority mechanism. | Cleanup opportunity |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Void cascade across schedule, detail, application, and session (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM563 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM563 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source SXM563.RPG usage; file sources for exam masters not staged*
*Document standard: Business View v2 | December 2026*