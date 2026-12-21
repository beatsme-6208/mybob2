# To Inform Exam Schedule Cancelled
## Entity Relationship Diagram (Business View)
> **Module:** To Inform Exam Schedule Cancelled (SST591CL / SST591)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMSDHL3, SXMSDD, SXMEAP, SGMEXM, SGMEXML1, TBLSTR, MENUPRF, MENUCTL, WRKLBL, WRKLBLL1, WRKFIL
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
| Exam Schedule | SXMSDHL3 | Schedule (read in date order from the month start) | The exam schedules being listed; source of the selection |
| Exam Detail | SXMSDD | Exam batch number | Candidate records per exam batch; candidate counting |
| Exam Application | SXMEAP | Application number | Application status; only 'A'/'S' candidates are counted |
| Exam Master | SGMEXM | Exam record number | Exam code and exam name shown on list rows |
| Exam Master Lookup | SGMEXML1 | Exam code | Resolves an entered exam code to exam number, name and group number |
| School Master | TBLSTR | School (exam centre) number | Exam centre name and short name; authority check target |
| Menu User Profile | MENUPRF | Signed-in user ID | Internal user number used for all authority checks |
| Menu Control | MENUCTL | Control key | Control record read at start-up |
| SMS Batch List | WRKLBL (logical WRKLBLL1) | As defined by SST592 (not staged) | Session work file with the prepared SMS batch |
| SMS Batch Text | WRKFIL | As defined by SST592 (not staged) | Session work file with the prepared SMS message text |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE ||--o{ EXAM_DETAIL : "has candidate records for"
    EXAM_DETAIL }o--o| EXAM_APPLICATION : "candidate application status"
    EXAM_SCHEDULE }o--|| EXAM_MASTER : "exam of"
    EXAM_MASTER_LOOKUP ||--|| EXAM_MASTER : "same exam keyed by code"
    EXAM_SCHEDULE }o--|| SCHOOL_MASTER : "held at centre"
    MENU_USER_PROFILE }o--o{ SCHOOL_MASTER : "authorised for via SGM527"
    EXAM_SCHEDULE ||--o{ SMS_BATCH_LIST : "selected batch prepared into"
    SMS_BATCH_LIST ||--|| SMS_BATCH_TEXT : "texted with"
    MENU_CONTROL ||--o{ EXAM_SCHEDULE : "session starts from"

    EXAM_SCHEDULE {
        date ExamDate
        string ExamStatus
        string ExamBatchNumber
        string ExamRecordNumber
        string ExamCentreNumber
        time ExamStartTime
        time ExamEndTime
    }
    EXAM_DETAIL {
        string ExamBatchNumber
        string DetailStatus
        string ApplicationNumber
    }
    EXAM_APPLICATION {
        string ApplicationNumber
        string ApplicationStatus
    }
    EXAM_MASTER {
        string ExamRecordNumber
        string ExamCode
        string ExamName
    }
    EXAM_MASTER_LOOKUP {
        string ExamCode
        string ExamRecordNumber
        string ExamName
        string GroupNumber
    }
    SCHOOL_MASTER {
        string SchoolNumber
        string SchoolName
        string SchoolShortName
    }
    MENU_USER_PROFILE {
        string UserId
        string InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
    }
    SMS_BATCH_LIST {
        string LayoutDefinedBySST592
    }
    SMS_BATCH_TEXT {
        string LayoutDefinedBySST592
    }
```

## 3. Entity Definitions

### 3.1 Exam Schedule (SXMSDHL3)

| Field | Type | Business meaning |
|---|---|---|
| Exam date (SXSDTE) | Numeric (YYYYMMDD) | Date of the exam schedule; the list is read in this order from the start of the selected month |
| Exam status (SXSSTS) | Char 1 | Schedule status; 'C' (cancelled) rows are skipped |
| Exam batch number (SXSBCH) | Numeric | Batch of the schedule; returned to the controller when the row is selected |
| Exam record number (SXEXMN) | Numeric | Exam the schedule belongs to; matches the entered exam code filter |
| Exam centre number (SXSSTR) | Numeric | School/exam centre the schedule is held at; authority check target |
| Exam start time (SXSSTI) | Time | Exam start time shown on the row |
| Exam end time (SXSETI) | Time | Exam end time shown on the row |

### 3.2 Exam Detail (SXMSDD)

| Field | Type | Business meaning |
|---|---|---|
| Exam batch number (SXSBCH) | Numeric | Batch the candidate record belongs to (positioned by the schedule's batch) |
| Detail status (SXDSTS) | Char 1 | Candidate record status; 'C' (cancelled) records are not counted |
| Application number (SXDAP#) | Numeric | The candidate's exam application (links to EXAM_APPLICATION) |

### 3.3 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| Application number (SXDAP#) | Numeric | Exam application (key) |
| Application status (SXESTS) | Char 1 | Only 'A' (approved) and 'S' (shortlisted) are counted as active candidates |

### 3.4 Exam Master (SGMEXM)

| Field | Type | Business meaning |
|---|---|---|
| Exam record number (SXEXMN) | Numeric | Exam (key) |
| Exam code (SXMSNM) | Char | Exam code shown on the row |
| Exam name (SXMNAM) | Char | Exam name shown on the row |

### 3.5 Exam Master Lookup (SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| Exam code | Char | Entered exam code (key of the lookup) |
| Exam record number (SXMNUM) | Numeric | Resolved exam number (used as the list filter) |
| Exam name (SXMNAM) | Char | Exam name filled in on the entry fields |
| Group number (SGBNUM) | Numeric | Exam group number (passed to the detail view) |

### 3.6 School Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School number (WXSSTR) | Numeric | Exam centre (key) |
| School name (STRNAM) | Char | Centre name filled in on the entry fields |
| School short name (STSHRT) | Char | Centre short name shown on list rows |

### 3.7 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | Char | Signed-in user ID (key; from the user profile) |
| Internal user number (INUSR#) | Numeric | Used in every SGM527 authority check; a fallback value is loaded when no profile record exists (exact value: Unable to determine from source code.) |

### 3.8 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key); opened, chained and closed at start-up |

### 3.9 SMS Batch List (WRKLBL, logical WRKLBLL1)

| Field | Type | Business meaning |
|---|---|---|
| (layout as defined by SST592) | -- | Per-session work file holding the prepared SMS batch for the selected exam batch; SST592 is not staged, so the record layout is "Unable to determine from source code." |

### 3.10 SMS Batch Text (WRKFIL)

| Field | Type | Business meaning |
|---|---|---|
| (layout as defined by SST592) | -- | Per-session work file holding the prepared SMS message text for the selected exam batch; SST592 is not staged, so the record layout is "Unable to determine from source code." |

## 4. Relationship Descriptions

- **EXAM_SCHEDULE -- EXAM_DETAIL:** an exam schedule's batch has one or more candidate
  records; the module reads them (in batch order) to count active candidates and
  decides whether the schedule is shown at all.
- **EXAM_DETAIL -- EXAM_APPLICATION:** each non-cancelled candidate record references an
  exam application; the candidate counts only when the application status is 'A'
  (approved) or 'S' (shortlisted).
- **EXAM_SCHEDULE -- EXAM_MASTER:** each schedule row resolves its exam record number to
  the exam code and exam name displayed on the row.
- **EXAM_MASTER_LOOKUP -- EXAM_MASTER:** the lookup file is the exam master keyed by
  exam code; it resolves the code entered (or returned by the Cmd 02 search) to the exam
  record number, name and group number.
- **EXAM_SCHEDULE -- SCHOOL_MASTER:** each schedule is held at an exam centre; the
  centre's name/short name is displayed, and the user must be authorised for the centre
  (SGM527) or the row is omitted.
- **MENU_USER_PROFILE -- SCHOOL_MASTER:** the user's internal number (from the menu user
  profile) is checked against each exam centre via SGM527, both at entry time and per
  list row.
- **EXAM_SCHEDULE -- SMS_BATCH_LIST -- SMS_BATCH_TEXT:** when a row is selected and
  accepted, the selected exam batch is prepared into the two session work files by
  SST592 (not staged); the controller hands them to the SMS sender SST895 and then
  removes and zaps the members.

## 5. Key Design Notes

- The module is read-only against all master files. The only writes in the whole run
  are performed by SST592 (not staged) into the two session work files.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The exam schedule list shown on screen is a derived, in-session subfile (display file
  SCRN2), not a stored entity.
- The candidate count on each row is computed at display time by walking the exam detail
  records of the batch and checking each application status; it is not stored.
- The work-file entities (SMS_BATCH_LIST / SMS_BATCH_TEXT) exist only for the duration
  of one accepted run; their member is created, overridden with shared access, used by
  SST592/SST895, and zapped again by the controller.

## 6. Known Gaps and Migration Notes

- SXMSDHL3, SXMSDD, SXMEAP, SGMEXM and SGMEXML1 have no staged file definitions in this
  folder; the field list above is derived from the staged RPG usage only (fields
  referenced in code).
- WRKLBL/WRKFIL/WRKLBLL1 record layouts are not staged; they are defined by SST592
  (not staged) -- "Unable to determine from source code."
- The exact key sequence of SXMSDHL3 is not documented in the staged source; the program
  positions it at a date (start of month) and reads sequentially.
- SGM527 (authority check) is a program, not a file; the authorisation rules it
  implements are "Unable to determine from source code." (not staged in this folder).

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST591CL.CLP, SST591.RPG, SST591FM.DSPF |
