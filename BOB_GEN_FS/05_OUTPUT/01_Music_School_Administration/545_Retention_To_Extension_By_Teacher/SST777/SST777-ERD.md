# Retention to Extension Course By Teacher
## Entity Relationship Diagram (Business View)

> **Module:** Retention to Extension Course By Teacher (SST777CL / SST777 / SST778JQ / SST781 (not staged) / SST778 / SST779, SST782, SST780 (not staged))
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SST777FM, TBLSTR, SGMCCUL1, STCMST, *SCHUAL (commented out), WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN, SSTMTML1, SSTMTML2, SGMCCU, SGMCCT, SGMCCV, SGMCLS, SGMCLJL1, SGMCUA (commented out), MENUCTL, MENUPRF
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

The panel program (SST777) collects the selection -- school base (single,
multi or blank = all), course unit (single, multi or blank = all), optional
teacher, Commencement Month From/To, report flags and run-at date/time -- and
validates it. On accept it writes the selected schools into the working
school list (WRKDLC) and the selected course units into the working
course-unit list (WRKDPT) when the fields were not filled by the multi-select
subfiles (which already populated them). The CL wrapper (SST777CL) allocates
the working member and submits the batch job (SST778JQ) with the selection.
The job allocates the full working-file family, opens the class master
(SGMCLS) as a query view for the From..To window, calls the class extractor
SST781 (not staged) to load the selected teacher's class records into
WRKDBT, then runs SST778. SST778 builds retention records (student class
records ending in the teacher class's month window) in WRKSSN, builds the
candidate extension course-unit set in WRKDBA, and for each retention record
finds up to three extension classes (same student, starting after the
retention class end, in a candidate unit) with each extension's class
teacher, storing the matches back on the retention record. The report
programs SST779/SST782/SST780 (not staged) then print the requested reports.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | School number (inferred) | Single-school validation; full list when blank |
| Course Unit Master | SGMCCUL1 | SCSRC | Unit code (inferred) | Single-unit validation; full list when blank |
| Teacher Master | STCMST | SCSRC | Teacher number (inferred) | Teacher validation and name |
| Working School List | WRKDLC | SCSRC (working) | School number | Per-request selected schools |
| Working Course Unit List | WRKDPT | SCSRC (working) | Unit code | Per-request selected course units |
| Class Record Work File | WRKDBT | SCSRC (working) | (see SST781) | Selected teacher's class records; report 2 source |
| Candidate Unit Work File | WRKDBA | SCSRC (working) | Unit code + class number (inferred) | Candidate extension course units |
| Student Detail Work File | WRKSSN | SCSRC (working) | Student number (inferred) | Retention records with up to 3 extension matches |
| Student Class Master L1 | SSTMTML1 | SCSRC | Student number (inferred) | Extension-matching source |
| Student Class Master L2 | SSTMTML2 | SCSRC | Class number (inferred) | Retention-build source |
| Course Unit Class Master | SGMCCU | SCSRC | Unit code (inferred) | Unit lookup for retention records |
| Course Master | SGMCCT | SCSRC | Course number (inferred) | Course/base fallback lookup |
| Course Unit Class List | SGMCCV | SCSRC | Unit code (inferred) | Class units attached to a selected unit |
| Class Master | SGMCLS | SCSRC | Class number (inferred) | Class window (query view on activity date) |
| Class Teacher Join | SGMCLJL1 | SCSRC | Class number (inferred) | Teacher of extension classes |
| Course Unit Advance To | SGMCUA | SCSRC | Unit code (inferred) | Advance-to source (commented out, 06083) |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Centre text; run-queue resolution (queue ref 8228) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |
| School User Access | *SCHUAL | SCSRC | User + school (inferred) | Store-access check (commented out, 24022) |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Physical file names appear only
> in the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

### Figure 4 -- Core Structure: Selection, Working Files, Masters, and Retention/Extension Matching

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_UNIT_MASTER {
        string UnitCode PK
        string UnitDescription
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_UNIT_LIST {
        string UnitCode
    }
    CLASS_RECORD_WORK {
        numeric School
        numeric Teacher
        string Unit
        numeric Class
        numeric StartDate
        numeric EndDate
    }
    CANDIDATE_UNIT_WORK {
        string UnitCode
        numeric ClassNumber
    }
    STUDENT_DETAIL_WORK {
        numeric StudentNumber
        numeric School
        numeric Class
        numeric CommencementMonth
        numeric RetentionEndDate
        string UnitCode
        numeric Extension1StartDate
        numeric Extension1Class
        string Extension1Unit
        numeric Extension1Teacher
        string ExtensionMatches2and3
    }
    STUDENT_CLASS_L2 {
        numeric StudentNumber
        numeric Class
        numeric StartDate
        numeric EndDate
        string ExitStatus
    }
    STUDENT_CLASS_L1 {
        numeric StudentNumber PK
        numeric Class
        numeric StartDate
        numeric EndDate
    }
    CLASS_MASTER {
        numeric ClassNumber PK
        string UnitCode
        numeric ActivityDate
    }
    CLASS_TEACHER_JOIN {
        numeric ClassNumber
        numeric Teacher
        numeric AssignmentStart
        numeric AssignmentEnd
    }
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_UNIT_LIST }o--|| COURSE_UNIT_MASTER : "selected unit"
    CLASS_RECORD_WORK }o--|| SCHOOL_MASTER : "class school"
    CLASS_RECORD_WORK }o--|| TEACHER_MASTER : "class teacher"
    STUDENT_CLASS_L2 }o--|| CLASS_MASTER : "student class"
    STUDENT_DETAIL_WORK }o--|| STUDENT_CLASS_L2 : "retention record"
    STUDENT_DETAIL_WORK }o--o{ CANDIDATE_UNIT_WORK : "candidate units"
    STUDENT_DETAIL_WORK }o--o{ STUDENT_CLASS_L1 : "extension matches"
    STUDENT_CLASS_L1 }o--|| CLASS_MASTER : "extension class"
    CANDIDATE_UNIT_WORK }o--|| COURSE_UNIT_MASTER : "candidate unit"
    CLASS_TEACHER_JOIN }o--|| CLASS_MASTER : "class assignment"
    CLASS_TEACHER_JOIN }o--|| TEACHER_MASTER : "assigned teacher"
```

> **Rendering note:** relationships are application-level reads inside SST778
> (extraction program); join keys are inferred from RPG chain/read usage
> because the file definitions are not staged.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the
staged sources.

### 3.1 School Master (TBLSTR) and Teacher Master (STCMST)

**Purpose:** TBLSTR validates a single entered school base (and is read
sequentially to fill the working list when the field is blank). STCMST
validates an entered teacher number; the teacher name is built by ARR004 from
the name fields.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric 3 (inferred) | PK (inferred) | CHAINTBLSTR in CHKSTR; SETLLTBLSTR in WRTDTA |
| School Name | STRNAM (inferred) | Character (inferred) | -- | Displayed on the panel |
| Teacher Number | (key field, inferred) | Numeric 5 (inferred) | PK (inferred) | CHAINSTCMST |
| Teacher Names | STFNAM / STLNAM / STONAM (inferred) | Character (inferred) | -- | ARR004 builds the display name |

### 3.2 Course Unit Master (SGMCCUL1)

**Purpose:** Validates a single entered course unit code and is read
sequentially to fill the working course-unit list when the field is blank.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Unit Code | SGUSNM (inferred) | Character 8 (inferred) | PK (inferred) | CHAINSGMCCUL1 in CHKCRU |
| Unit Number | SGUNUM (inferred) | Numeric (inferred) | -- | Carried into WRKDPT (ASNUM) |
| Unit Description | SGUDSC (inferred) | Character 40 (inferred) | -- | Displayed on the panel |

### 3.3 Working Lists (WRKDLC and WRKDPT)

**Purpose:** Per-request working-file members. WRKDLC carries the selected
schools (one record per school, WSTORE = school number); WRKDPT carries the
selected course units (ASNUM = unit number, with department/class fields
zeroed for the "all" case). Written by SST777 or by the multi-select
subfiles; read by SST781 (not staged) and SST778.

> **Gap:** file sources not staged; SST781 (reader) not staged.

### 3.4 Class Record Work File (WRKDBT)

**Purpose:** The selected teacher's class records, extracted by SST781
(not staged). Each record carries the school (WTRNUM), unit (WITEMN), class
(WCLNUM), student (WSNUMB), course/unit details (WSTELH, WGBNUM, WCJTCH), and
the class month window (WFYYMM, WTYYMM, WSMCSD, WSMCED). SST778 reads it to
drive the retention build; the job also opens it sorted (WRKDBT2) for SST780.

> **Gap:** file source not staged; extraction program SST781 not staged.

### 3.5 Candidate Unit Work File (WRKDBA)

**Purpose:** The candidate extension course-unit set built by SST778. Entries
are (class number, unit number) pairs from: the class units attached to each
selected unit (SGMCCV) and the selected units themselves (SGMCCU, 06037). The
third source (SGMCUA unit advance-to) is commented out (06083). Matched via
the key (QGUNCX, QGUNUM).

> **Gap:** file source not staged.

### 3.6 Student Detail Work File (WRKSSN)

**Purpose:** The retention records with extension matches. One record per
student class record satisfying BR-014, carrying: school (SSNSTR), class
(SSNCLN), commencement month (SSNCMM), end date (SSNASD), base (SSNBNM),
sub-base (SSNSBS), category (SSNCAT), unit number/code/description (SSNUNM/
SSNUNM-related, SSNUSM), course number/description (SSNCNM, SSNCSM), base
group (SSNSCT), student number (SSNSNM), retention start/end (SSNCSD/SSNCED),
exit status (SSNETX), exit reason (SSNRSN), teacher fields (SSNSSD/SSNSTH/
SSNDAY/SSNTCH), and up to three extension matches:
(1) start date SSN001, class SSN002, unit SSN003, teacher SSN004;
(2) SSN005-SSN008; (3) SSN009-SSN012.

> **Gap:** file source not staged (field names above are as used by SST778).

### 3.7 Student Class Masters (SSTMTML1 and SSTMTML2)

**Purpose:** The two keyed views of student class records. SSTMTML2 (keyed by
class number, fields W-prefixed in SST778) is the retention-build source:
each student's class record in a selected class is examined for the end-date
window. SSTMTML1 (keyed by student number, SSM-prefixed) is the
extension-matching source: the same student's other class records are
examined for classes starting after the retention class end.

> **Gap:** file sources not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | SSNUMB (inferred) | Numeric (inferred) | SSTMTML1 key | Matched across the two files |
| Class Number | SSMCCL (inferred) | Numeric (inferred) | SSTMTML2 key | SETLLWCLNUM |
| Class Start / End | SSMCSD / SSMCED (inferred) | Numeric 6 YYMMDD (inferred) | -- | Window and ordering tests |
| Unit Number | SSMCCL-related unit field (inferred) | Character (inferred) | -- | CHAINSGMCCU lookup |
| Course Number | (inferred) | Character (inferred) | -- | Fallback lookup |
| Exit Status / Reason | SMTETX / SMTXTX / SMTRSN (inferred) | Numeric (inferred) | -- | Carried on the retention record; former exit filter removed 14/03/2007 |

### 3.8 Class Master (SGMCLS) and Course Lookup Files

**Purpose:** SGMCLS is opened by the job as a query view restricted to the
From..To activity-date window; SST778 chains it by class number to confirm an
extension class exists and to get its unit. SGMCCU resolves a unit code to
its course/unit details on the retention record. SGMCCT is the fallback
course lookup (by course number) for base, sub-base, category and course
description. SGMCCV lists the class units attached to a selected course unit.
SGMCLJL1 maps a class to its teacher over an assignment period.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | SCLASD is the activity date; class key (inferred) | Numeric (inferred) | PK (inferred) | CHAINSGMCLS |
| Activity Date | SCLASD (inferred) | Numeric 6 YYMMDD (inferred) | Query filter | Between FRDATE and ENDATE |
| Unit Code | SGUNUM (inferred) | Character (inferred) | -- | Carried on the retention record |
| Base / Sub-base / Category | SGBNUM / SGBSBS / SGBCAT (inferred) | Numeric (inferred) | -- | From SGMCCT fallback |
| Class Teacher | SCJTCH (inferred) | Numeric 5 (inferred) | -- | From SGMCLJL1 |
| Assignment Period | SCJSDT / SCJEDT (inferred) | Numeric 6 (inferred) | -- | Must cover the extension class start date |

---

## 4. Relationship Descriptions

All relationships are application-enforced only (no database referential
integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, read-only | Confirmed | Panel writes selected (or all) schools; SST781 (not staged) reads them. |
| R-002 | Working Course Unit List | Course Unit Master | WRKDPT -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Panel writes selected (or all) units; SST778 reads them for the candidate set. |
| R-003 | Class Record Work | School Master / Teacher Master | WRKDBT -> TBLSTR / STCMST | Many-to-one, read-only | Confirmed | Each extracted class record carries its school and teacher. |
| R-004 | Student Class L2 | Class Master | SSTMTML2 -> SGMCLS | Many-to-one, read-only | Confirmed | Retention build reads student class records per selected class; SGMCLS confirms the class and its unit. |
| R-005 | Student Detail Work | Student Class L2 | WRKSSN -> SSTMTML2 | One-to-one (source record) | Confirmed | One retention record per qualifying student class record. |
| R-006 | Student Detail Work | Candidate Unit Work | WRKSSN -> WRKDBA | Match filter | Confirmed | An extension class is matched only when its unit is in the candidate set (CSECVN CHAINWRKDBA). |
| R-007 | Student Detail Work | Student Class L1 | WRKSSN -> SSTMTML1 | One-to-many (up to 3 kept) | Confirmed | Extension matches: same student, class start after retention class end. |
| R-008 | Student Class L1 | Class Master | SSTMTML1 -> SGMCLS | Many-to-one, read-only | Confirmed | Extension class existence and unit resolution. |
| R-009 | Class Teacher Join | Class Master / Teacher Master | SGMCLJL1 -> SGMCLS / STCMST | Many-to-one, read-only | Confirmed | Teacher of the extension class where the assignment period covers the class start date. |
| R-010 | Candidate Unit Work | Course Unit Master | WRKDBA -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Candidate set built from selected units (SGMCCV class units + SGMCUC chain). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Working-file family | One member name is added to 8 working files plus 4 logical views (WRKDBTL3, WRKPSTL1, WRKSCNL1, WRKEANL4) by the batch job; the CL wrapper adds it to WRKDLC/WRKDPT first. |
| Blank = all | Blank school, unit and teacher all expand to the full master population at panel accept time. |
| Query view window | The class master window (1st of From month to 31st of To month) is enforced with OPNQRYF on SCLASD. |
| Fixed 3-match limit | At most three extension matches are stored per retention record (fixed field pairs SSN001-SSN012). |
| Report dispatch | The job dispatches up to three report programs (SST779, SST782, SST780) based on the two flags; all are not staged. |
| Staging artifacts | 06037 (advance-to unit added), 06083 (SGMCUA source and TFR/TRM skip commented out), 14037 (exit-status filter removed), 24022 (store-access check commented out) annotations mark the evolution of the staged copy. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SST781 not staged | Class-record extraction logic absent. | Retention population cannot be fully documented or tested |
| SST779 / SST782 / SST780 not staged | All report programs absent. | Printed content of all reports Unable to determine from source code |
| SGMCUA source disabled (06083) | Unit advance-to candidate source commented out. | Extension matches narrower than the historical design |
| Store-access check disabled (24022) | SCHUAL + SGM527 commented out in the panel. | Possible over-exposure of schools; verify on live system |
| Many working files not staged | WRKDBT/WRKDBA/WRKSSN/WRKPST/WRKSCN/WRKEAN definitions absent. | Migration risk -- recover the definitions |
| No database-level referential integrity | R-001..R-010 are application-enforced. | Data integrity risk |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: selection, working files, masters, retention/extension matching (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SST777 (module S545) from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram are business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SST777 ERD -- Business View v2.0, module S545.*
