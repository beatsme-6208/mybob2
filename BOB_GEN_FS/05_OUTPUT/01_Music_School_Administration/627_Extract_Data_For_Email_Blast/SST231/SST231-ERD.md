# Extract Data For Email Blast
## Entity Relationship Diagram (Business View)
> **Module:** Extract Data For Email Blast (SST231CL / SST231)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** QUSRPRF, MENUPRF, MENUCTL, TBLSTR, SGMCCUL1, SGMCCT, WRKDPT, WRKLC (CLP) / WRKDLC (RPG file spec), SCHUAL (no active access from SST231; CHAIN line commented out), SSMAIL (header-comment reference only)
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
| User Profile | QUSRPRF | User ID | Signed-in user identification (user ID read at program start) |
| Menu Preference | MENUPRF | User ID | Supplies the internal user number used for the school link key |
| Menu Control | MENUCTL | Control key 1 | Chained at entry (no failure handling visible) |
| User School Link | TBLSTR | Internal user number + school number | Gate for a single-entered school; carries the school name |
| Course Unit Lookup | SGMCCUL1 | Course unit code | Course unit existence, description, course unit number, course code |
| Course Master | SGMCCT | Course code | The selected course unit must carry an existing course |
| School Selection | WRKLC (CLP) / WRKDLC (RPG file spec), per-session member | School number | Selected school scope written for the extraction job |
| Course Unit Selection | WRKDPT, per-session member | Course unit number | Selected course unit scope written for the extraction job |
| System Control Option | resolved via MENU16 (option 9322; not staged) | Option code | Names the job queue the extraction job is submitted to |
| Marketing Consent Record | SSMAIL (not staged) | n/a | Downstream target of the extraction (header comment reference only) |
| School User Authorisation | SCHUAL (not staged) | n/a | No active access from SST231 (the CHAIN SCHUAL line is commented out); the cross-school check is performed by the active SGM527 call (SGM527 opens SCHUAL per its staged source) |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD** (mermaid source below; rendered image to be created separately)

```mermaid
erDiagram
    USER_PROFILE ||--|| MENU_PREFERENCE : "profiled in"
    MENU_PREFERENCE ||--o{ USER_SCHOOL_LINK : "links to schools"
    USER_SCHOOL_LINK ||--o{ SCHOOL_SELECTION : "authorises rows"
    COURSE_UNIT_LOOKUP }o--|| COURSE_MASTER : "has course"
    COURSE_UNIT_LOOKUP ||--o{ COURSE_UNIT_SELECTION : "selected as"
    SYSTEM_CONTROL_OPTION ||--o| EXTRACTION_JOB : "routes to job queue"

    USER_PROFILE {
        string UserId
    }
    MENU_PREFERENCE {
        string UserId
        numeric InternalUserNumber
    }
    USER_SCHOOL_LINK {
        numeric InternalUserNumber
        numeric SchoolNumber
        string SchoolName
    }
    COURSE_UNIT_LOOKUP {
        string CourseUnitCode
        string CourseUnitDescription
        string CourseUnitNumber
        string CourseCode
    }
    COURSE_MASTER {
        string CourseCode
    }
    SCHOOL_SELECTION {
        numeric SchoolNumber
        string MultiStoreFlag
    }
    COURSE_UNIT_SELECTION {
        string CourseUnitNumber
        numeric Department
        numeric SubDepartment
        numeric Class
        numeric SubClass
    }
    SYSTEM_CONTROL_OPTION {
        string OptionCode9322
        string JobQueueName
    }
    EXTRACTION_JOB {
        string JobNameSST232JQ
        date RunAtDate
        time RunAtTime
    }
```

## 3. Entity Definitions

Field meanings are derived from the program's usage (C-specs and F-specs); the DDS for
these files is not staged.

### 3.1 User Profile (QUSRPRF)

| Field | Type | Business meaning |
|---|---|---|
| USERID | Char 8 | Signed-in user ID (read from the user profile at program start); key into the menu preference record |

### 3.2 Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| USERID | Char | User ID (key) |
| INUSR# | Numeric | Internal user number; first part of the school link key; zeroed for a user with no record |

### 3.3 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record key 1; chained at entry (no failure branch in the staged code) |

### 3.4 User School Link (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| INUSR# (internal user number) | Numeric | First key part: the user's internal number from the menu preference record |
| STRNUM (school number) | Numeric 3 | Second key part: the school; a link record must exist for a single-entered school |
| STRNAM (school name) | Char | School name displayed in the school label on screen |

### 3.5 Course Unit Lookup (SGMCCUL1)

| Field | Type | Business meaning |
|---|---|---|
| WGUSNM (course unit code) | Char 8 | Course unit code entered on screen (key) |
| SGUDSC (course unit description) | Char | Description displayed in the course unit label |
| SGUNUM (course unit number) | Char | Course unit number written to the selection work file |
| SGCNUM (course code) | Char | Course code that must exist in the course master |

### 3.6 Course Master (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM (course code) | Char | Course code (key); the selected course unit must resolve to a course here |

### 3.7 School Selection (WRKLC per CLP / WRKDLC per RPG file spec, per-session member)

| Field | Type | Business meaning |
|---|---|---|
| WSTORE (school number) | Numeric 3 | The selected school; the record is keyed on it |
| MTRNUM (multi-store flag) | Char 1 | 'Y' on a written single-selection record; 'N' (all) is returned to the job when no school is entered |

Note: the name discrepancy (WRKLC vs WRKDLC) is a Known Gap; the record layout above is
the layout as used in the staged code.

### 3.8 Course Unit Selection (WRKDPT, per-session member)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM (course unit number) | Char | Course unit number (key); written for a single-entered course unit |
| IDEPT (department) | Numeric | Department selector; zeroed for a single course unit (all departments) |
| ISDEPT (sub-department) | Numeric | Sub-department selector; zeroed (all) |
| ICLAS (class) | Numeric | Class selector; zeroed (all) |
| ISCLAS (sub-class) | Numeric | Sub-class selector; zeroed (all) |

### 3.9 System Control Option (via MENU16, option 9322)

| Field | Type | Business meaning |
|---|---|---|
| Option code 9322 | Char | System control option resolved by the controller |
| Job queue name (alphabetic value) | Char | Job queue to which the extraction job SST232JQ is submitted |

### 3.10 Marketing Consent Record (SSMAIL, not staged)

| Field | Type | Business meaning |
|---|---|---|
| Cumulative flag (CUMFLG per header) | n/a | Flags 1, 2, 5, 6 = consent; "all" = not-consent option. Referenced in the SST231 header comment only; actual layout and use are in SST232JQ (not staged) |

## 4. Relationship Descriptions

- **USER_PROFILE -- MENU_PREFERENCE:** the signed-in user ID keys the per-user
  preference record; the record supplies the internal user number. A new user (no
  record) starts with a zeroed internal number.
- **MENU_PREFERENCE -- USER_SCHOOL_LINK:** the internal user number is the first part
  of the school link key; a user can have link records for several schools, and a
  single-entered school is usable only if the link record exists.
- **USER_SCHOOL_LINK -- SCHOOL_SELECTION:** a school written to the selection work file
  in single mode must correspond to a user-school link record for the signed-in user.
  In multi mode the rows are written by the multi-school selection program (SST632,
  not staged) under the same session override.
- **COURSE_UNIT_LOOKUP -- COURSE_MASTER:** each course unit lookup record carries a
  course code that must exist in the course master; otherwise the course unit cannot be
  used.
- **COURSE_UNIT_LOOKUP -- COURSE_UNIT_SELECTION:** a selected course unit produces one
  selection work-file record with the department / sub-department / class / sub-class
  selectors zeroed (meaning "all of that course unit"). In multi mode the rows are
  written by SST633 (not staged).
- **SYSTEM_CONTROL_OPTION -- EXTRACTION_JOB:** system control option 9322 names the job
  queue on which the controller submits the extraction job (immediately or with a
  schedule date/time).

## 5. Key Design Notes

- The module is a selection front-end for a batch job. All master files are read-only;
  the only writes are the two selection work files (school selection, course unit
  selection).
- The per-session work-file member is the hand-off vehicle: its name is passed as a
  parameter to the submitted job, which reads the same selection records.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The school selection file name is inconsistent in the staged source (WRKLC in the
  controller and RPG C-specs, WRKDLC in the RPG file specification); the effective
  file cannot be confirmed from the staged source.
- SSMAIL and SCHUAL are not active file accesses of this module: SSMAIL appears only
  in a header comment (used by the extraction job), and the only CHAIN to SCHUAL in
  SST231 is commented out (lines 415-417); the cross-school check is performed by the
  active SGM527 call instead (see FS BR-008).

## 6. Known Gaps and Migration Notes

- The downstream extraction job (SST232JQ) and its output files are not staged; the
  destination of the selection work files after submission is "Unable to determine from
  source code."
- DDS definitions are not staged for TBLSTR, MENUPRF, MENUCTL, SGMCCUL1, SGMCCT,
  WRKDPT or the school selection work file; field meanings are derived from program
  usage only.
- The multi-selection programs SST632 and SST633 are not staged; the layout of the rows
  they write to the selection work files beyond the single-mode fields is "Unable to
  determine from source code."
- MENU16 (system control lookup) is not staged; the meaning of the returned fields is
  inferred from the call site (job queue taken from the alphabetic value).

## Diagram File Index

| Figure | Status |
|---|---|
| Figure 4 -- ERD | mermaid source in section 2; rendered image to be created separately |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SST231CL.CLP, SST231.RPG, SST231FM.DSPF |
