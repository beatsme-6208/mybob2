# Active Student Extract And Download
## Entity Relationship Diagram (Business View)

> **Module:** Active Student Extract And Download (SST888CL / SST888 / SST889JQ / SST889J2 / SST889)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SST888FM (DSPF), MENUCTL, MENUPRF, TBLSTR, SGMCCUL1, SGMCCT, SGMBSE, SSTMST, STCMST, SSTMOV, WRKSSN, WRKSSN1/WRKSSN2 (query files), WRKDPT, WRKDLC, WORKFILE, SGPOST1, *CGIRX
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## 1. Entity Overview

The interactive part of this module touches control/preference files and two per-run
selection work files (the chosen store and the chosen course unit). The business data flow
lives in the background job: the per-student population is extracted into a per-run work file
(by the unstaged SST890), the detail writer (SST889) resolves names/statuses from several
master tables and writes CSV rows, and the summary writer (the unstaged SST115) produces a
second CSV.

| Business Entity | Physical File | Key | Role in this module | Staged? |
|---|---|---|---|---|
| System User (IBM i user profile) | *USRID (pseudo file) | user profile name | Identity of the logged-on user; used to chain User Preference | System |
| User Preference | MENUPRF | IBM i user profile name | Chained read-only at startup; a 5-digit user number is retrieved but used only in the commented-out sales-team check (BR-001) | CTLSRC (def not staged) |
| System Control | MENUCTL | control key 1 | Screen descriptions (DSC) and footer shown on SCRN1 | CTLSRC |
| Store | TBLSTR | Store Number (STRNUM) | Validates a single school entry (SST888) and resolves the store short name in the CSV (SST889) | Staged (_SUBPROGRAMS) |
| Course Unit | SGMCCUL1 | Course Unit Number | Validates a single course-unit entry and shows its description (SST888); the level/type/description copy in SST889 is commented out | Staged (_SUBPROGRAMS, LF) |
| Course | SGMCCT | Course Number (SGCNUM) | Confirms the selected course unit's course exists (SST888) | Staged (_SUBPROGRAMS) |
| Base | SGMBSE | Base Number | Resolves the base name shown in the CSV "Base" column (SST889) | Staged (_SUBPROGRAMS) |
| Student Master | SSTMST | Student Number (SSNUMB) | Chained by student number to fetch gender and occupation (SST889); both CSV columns removed in 310521 | Staged (_SUBPROGRAMS) |
| Staff/Teacher Master | STCMST | (teacher-number field) | Chained (commented out only) for teacher name/join-date (SST889) | Not staged |
| Student Movement | SSTMOV | Exit Status Code | Resolves the exit status text shown in the CSV "Exit Sts" column (SST889) | Staged (_SUBPROGRAMS) |
| Active Student Extract Record | WRKSSN (per-run member) | (per SST890; query-file keys use SSNCSM/SSNUSM/SSNSTR/SSNTX2/SSNCLN and SSN002) | Per-student extract; populated by the unstaged SST890 and read by the writers | Not staged |
| School Selection | WRKDLC (per-run member) | Billing Store (WSTORE) | Carries the selected single store into the job | Staged (_SUBPROGRAMS; layout is "Delivery Charge Work File") |
| Course Unit Selection | WRKDPT (per-run member) | ASNUM (+ dept/sub-dept/class/sub-class) | Carries the selected single course unit into the job | Staged (_SUBPROGRAMS; layout is "Vendor/Dept/Sub Dept as Key") |
| Extract CSV Output | WORKFILE (per-run member) | -- (512-byte fixed records, sequential) | CSV rows written by SST889 (detail) / SST115 (summary); copied to a stream file and e-mailed | Not staged |
| Download Message | SGPOST1 (per-run member) | -- (not staged) | E-mail message body; copied to a stream file; populator not staged | Not staged |
| Legacy Report File | *CGIRX (base file) | -- (258-byte fixed records) | Legacy output still emitted by SST889; member management commented out (BR-026) | Not staged |
| Work File Query | WRKSSN1 / WRKSSN2 (OPNQRYF) | detail: 5 fields; summary: 6 fields (adds SSN002) | Opened and closed by the jobs around the writer calls; unused by any staged program (BR-024) | Runtime-generated |

---

## 2. ERD Diagram

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE.
> Entity attribute details are limited to what the staged source proves. WRKSSN, WORKFILE,
> SGPOST1, and *CGIRX are not staged as definitions; their attributes are inferred from
> usage in SST889/SST889JQ/SST889J2 and the CPYTOIMPF/O-spec parameters.

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SYSTEM_USER {
        string UserProfileName PK
    }
    USER_PREFERENCE {
        string UserProfileName PK
        string UserNumber
    }
    SYSTEM_CONTROL {
        string ControlKey PK
        string SystemNameCentred
        string ScreenFooter
    }
    STORE {
        string StoreNumber PK
        string StoreName
        string StoreShortName
    }
    COURSE_UNIT {
        string CourseUnitNumber PK
        string CourseNumber FK
        string UnitDescription
    }
    COURSE {
        string CourseNumber PK
    }
    BASE {
        string BaseNumber PK
        string BaseName
    }
    STUDENT_MASTER {
        string StudentNumber PK
        string GenderCode
        string OccupationCode
    }
    STUDENT_MOVEMENT {
        string ExitStatusCode PK
        string MovementStatus
    }
    ACTIVE_STUDENT_EXTRACT {
        string StudentNumber
        string Course
        string CourseUnit
        string Store
        string StoreBaseNumber
        string Age
        string ExitStatusCode
    }
    EXTRACT_CSV_OUTPUT {
        string CsvRow512 "fixed 512-byte records"
    }
    SCHOOL_SELECTION {
        string SelectedStore "Billing Store"
    }
    COURSE_UNIT_SELECTION {
        string SelectedUnitNumber
    }
    SYSTEM_USER ||--o| USER_PREFERENCE : "has at most one preference record"
    COURSE_UNIT ||--o| COURSE : "references its course"
    STORE ||--o{ ACTIVE_STUDENT_EXTRACT : "has zero or more extracted students"
    BASE ||--o{ ACTIVE_STUDENT_EXTRACT : "has zero or more extracted students"
    STUDENT_MASTER ||--o{ ACTIVE_STUDENT_EXTRACT : "holds demographics for extracted students"
    STUDENT_MOVEMENT ||--o{ ACTIVE_STUDENT_EXTRACT : "provides the exit status text"
    ACTIVE_STUDENT_EXTRACT }o--|| EXTRACT_CSV_OUTPUT : "each detail record becomes one CSV row"
```

> **Rendering note:** The Staff/Teacher Master (STCMST), the Download Message (SGPOST1), the
> Legacy Report File (*CGIRX), and the Work File Query files (WRKSSN1/WRKSSN2) have no
> provable relationship to the other entities from the staged source and are therefore
> described in the entity definitions and design notes rather than drawn in the diagram.

---

## 3. Entity Definitions

### 3.1 System User (IBM i user profile, *USRID)

**Purpose:** The IBM i pseudo file that exposes the logged-on user profile. SST888 reads the
profile name (SDS columns 254-263) to chain the User Preference record. No business
attributes are stored here.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (SDS 254-263) | Identity of the logged-on IBM i user |

### 3.2 User Preference (MENUPRF)

**Purpose:** One preference record per IBM i user profile. SST888 chains it by user profile
name at startup and retrieves a 5-digit user number (INUSR# = MENUSR when found, 0 when not).
The retrieved value is used only by the commented-out sales-team access check (BR-001); the
staged source never uses it otherwise. File definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| User Profile Name | Char (key) | Chain key -- the logged-on user profile |
| User Number | Numeric 5,0 (MENUSR, from source usage) | Retrieved at startup; only referenced by the commented-out SGM527 check |

### 3.3 System Control (MENUCTL)

**Purpose:** Screen descriptions and footer text for SCRN1. Opened, chained on key 1, and
closed at startup of both SST888 (interactive) and SST889 (batch writer). Source library:
BIBASSRC/CTLSRC. Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Control Key | (key 1) | Single control record |
| System Name Centred | Char 40 (CTLCTR) | Top-of-screen system name on SCRN1 |
| Screen Description 1 | (DSC,1) | "(Blank = all)" -- course-unit field text |
| Screen Description 2 | (DSC,2) | "(Blank = all authorised schools)" -- school field text |
| Screen Description 3 | (DSC,3) | "Multi-selected" -- shown when a picker is used |
| Screen Title Footer | Char 78 (CTLSCR) | Bottom-of-screen footer on SCRN1 |

### 3.4 Store (TBLSTR)

**Purpose:** The store master. SST888 chains it on the entered school number to validate the
school (ERR,1 if missing) and to display the store name; SST889 chains it on the extract
record's store field to resolve the store short name for the CSV "Sch" column. Source
library: BIBASSRC/MMSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Store Number | (STRNUM, key) | 3-digit store code; chain key from the screen (WTRNUM) and from WRKSSN.SSNSTR |
| Store Name | (STRNAM) | Displayed next to the School field on SCRN1 |
| Store Short Name | (STSHRT) | Shown in the detail CSV "Sch" column |

### 3.5 Course Unit (SGMCCUL1)

**Purpose:** The course unit table. SST888 chains it on the entered course-unit number to
validate the unit (ERR,2 if missing), display its description (SGUDSC), and to confirm the
unit's course number exists in the course master (ERR,17 if not). In SST889 the same chain is
commented out; only dangling N99 references to SGUTYP/SGUDSC remain (so the CSV Level/Type/
description are not populated from it). Source library: BIBASSRC/SCSRC (staged as a logical
file in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Course Unit Number | (chain key, from WGUSNM) | Unit code entered on SCRN1 |
| Unit Number (SGUNUM) | (numeric) | Written to the WRKDPT selection file (ASNUM) |
| Course Number (SGCNUM) | (numeric) | The unit's course; validated against the course master |
| Unit Description (SGUDSC) | Char 40 | Displayed next to the Course Unit field |
| Level (SGULVL) | Char 2 | (copy to CSV commented out in SST889) |
| Type (SGUTYP) | Char 1 | (referenced by a dangling N99 in SST889) |

### 3.6 Course (SGMCCT)

**Purpose:** The course master. SST888 chains it on the selected course unit's course number
to confirm the course exists (ERR,17 "Course code does not exist for course unit selected."
if missing). Source library: BIBASSRC/SCSRC (staged in _SUBPROGRAMS; UNIQUE key SGCNUM 6,0).
Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Course Number | Numeric 6,0 (SGCNUM, UNIQUE key) | Chain key from the course unit (SGCNUM) |

### 3.7 Base (SGMBSE)

**Purpose:** The base master. SST889 chains it on the extract record's base number (SSNBNM)
to resolve the base name shown in the CSV "Base" column (ZTBADS). Source library:
BIBASSRC/SCSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Base Number | (chain key, from SSNBNM) | Base code |
| Base Name | (SGBSNM) | 8-char base name shown in the CSV "Base" column |

### 3.8 Student Master (SSTMST)

**Purpose:** The student master, keyed by Student Number. SST889 chains it on the extract
record's student number (WRKSSN.SSNSNM -> SSTMST.SSNUMB) to fetch the gender code and
occupation code. Both CSV columns were removed in modification 310521, but the fields are
still fetched into work fields (ZTGENC, ZSOCCU) that are no longer written to the CSV. Source
library: BIBASSRC/SCSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Student Number | Numeric 8,0 (SSNUMB, key) | Chain key from WRKSSN.SSNSNM |
| Gender Code | Char 1 (SSGENC) | Fetched to ZTGENC; CSV column removed (310521) |
| Occupation Code | Char 3 (SSOCU) | Fetched to ZSOCCU; CSV column removed (310521) |

### 3.9 Staff/Teacher Master (STCMST)

**Purpose:** A master file chained, in commented-out code only, on a teacher-number field
(WRKSSN.SSNTCH) to fetch a teacher's name (STFNAM/STLNAM/STONAM, built via ARR004) and join
date (STJDAT) for the detail CSV "Teacher Name"/"Tchr JDate" columns. The chain is commented
out in the staged source, so those columns are never populated. Definition not staged; the
file name's business meaning is inferred from the STxxx name fields and is Unable to
determine from source code whether it is a staff or course-teacher table.

| Field | Type | Business meaning |
|---|---|---|
| (teacher-number key) | (from SSNTCH) | Chain key in the commented-out teacher block |
| Teacher First/Middle/Other Name | (STFNAM/STLNAM/STONAM) | Built into a name via ARR004 (commented) |
| Teacher Join Date | (STJDAT) | (commented) |

### 3.10 Student Movement (SSTMOV)

**Purpose:** The movement/exit-status table. SST889 chains it on the extract record's exit
status code (SSNETX) to resolve the status text shown in the CSV "Exit Sts" column (ZEXT).
The entry-status chain (by SSNXTX) is commented out, so the "Entry Sts" column is blank.
Source library: BIBASSRC/SCSRC (staged in _SUBPROGRAMS). Read-only.

| Field | Type | Business meaning |
|---|---|---|
| Exit Status Code | (chain key, from SSNETX) | Exit status on the extract record |
| Movement Status | Char 3 (SMVSNM) | Shown in the CSV "Exit Sts" column |

### 3.11 Active Student Extract Record (WRKSSN, per-run member)

**Purpose:** The per-run work file holding one record per active student. SST889JQ creates a
per-run member and overrides WRKSSN to it (shared access); the unstaged SST890 is presumed to
populate it; SST889 (detail) and SST115 (summary) read it. Definition NOT staged -- field
meanings are inferred from usage in SST889 and the OPNQRYF keys.

| Business Field (inferred) | Physical Field | Description |
|---|---|---|
| Student Number | SSNSNM | CSV "Student#"; chain key to the student master |
| Course | SSNCSM | CSV "Course"; first query-file key field |
| Course Unit | SSNUSM | CSV "CrseUnit"; second key field |
| Store | SSNSTR | Chained to the store master; third key field |
| Class Type | SSNTX2 | Fourth key field (replaced the old postal field per 201125) |
| (unnamed field) | SSN002 | Summary-only key field; meaning Unable to determine from source code |
| Class Number | SSNCLN | CSV "Class#" column (live copy); last key field |
| Store Base Number | SSNBNM | Chained to the base master |
| Age | SSN001 | CSV "Age" column |
| Birth Date | SSNASD | CSV "BirthDate" column |
| Course Start Date | SSNCSD | CSV "Str Date" column |
| Course End Date | SSNCED | CSV "End Date" column |
| Exit Status Code | SSNETX | Chained to the movement table (exit status) |
| Postal | SSNTX1 | First 2 characters shown in the CSV "Postal" column |
| Class Start Time | SSNSTH | Feeds the computed "No. Of Hrs" (CMPHR); the direct "StrTime" copy is commented out |
| Class End Time | SSNETH | Feeds the computed "No. Of Hrs" (CMPHR); the direct "EndTime" copy is commented out |
| Day Code | SSNDAY | (CSV assignment commented out) |

### 3.12 School Selection (WRKDLC, per-run member)

**Purpose:** Per-run selection work file: when a single store is chosen, its number is written
under Billing Store (WSTORE). SST888CL creates the member during the interactive run; SST888
writes it on acceptance (WRTDTA); SST889JQ re-overrides and later removes it. Physical file:
WRKDLC (staged in _SUBPROGRAMS; staged layout is the "Delivery Charge Work File" -- repurposed
here).

| Field | Type | Business meaning |
|---|---|---|
| Selected Store | Numeric 3,0 (WSTORE, key) | The chosen single school number |

### 3.13 Course Unit Selection (WRKDPT, per-run member)

**Purpose:** Per-run selection work file: when a single course unit is chosen, its unit number
is written under ASNUM with the department/sub-department/class/sub-class keys zeroed. SST888
resolves the unit via the course unit table and writes it (WRTDTA). Physical file: WRKDPT
(staged in _SUBPROGRAMS; staged layout is "Vendor/Dept/Sub Dept as Key").

| Field | Type | Business meaning |
|---|---|---|
| Selected Unit Number | (ASNUM, key) | From the course unit table's unit number (SGUNUM) |
| Department / Sub-Dept / Class / Sub-Class | (IDEPT, ISDEPT, ICLAS, ISCLAS) | Written zero |

### 3.14 Extract CSV Output (WORKFILE, per-run member)

**Purpose:** The per-run output work file (512-byte fixed records). SST889 writes the detail
CSV rows (one header row plus one row per extracted student); SST115 writes the summary rows.
The job copies the member to a stream file (PC-ASCII, LF-delimited) which is e-mailed as an
attachment. Definition not staged; the detail layout is defined by the O-spec of SST889.

| Field | Type | Business meaning |
|---|---|---|
| CSV Row | Char 512 (fixed) | Quoted, comma-separated columns (26 detail columns per BR-017/BR-025) |

### 3.15 Download Message (SGPOST1, per-run member)

**Purpose:** Per-run work file holding the e-mail message body. The jobs create and override a
per-run member and copy it to a stream file (CRLF-delimited). Who populates it is Unable to
determine from source code (not written by SST889; presumably SST890 or an unstaged helper).
Definition not staged.

| Field | Type | Business meaning |
|---|---|---|
| Message Body | (not available) | Text copied to the e-mail message stream file; layout Unable to determine from source code |

### 3.16 Legacy Report File (*CGIRX)

**Purpose:** A legacy 258-byte fixed output file still declared by SST889 (F-spec + O-spec);
the writer emits every detail row to it in addition to WORKFILE. Member management (ADDMBR/
OVRDBF/ZAPMBR) is commented out in the job, so the BASE file is written directly on every
detail run. Definition not staged; see BR-026.

| Field | Type | Business meaning |
|---|---|---|
| (legacy row) | Char 258 (fixed) | Layout per the SST889 O-spec (external relative to WORKFILE); not a per-run member |

---

## 4. Relationship Descriptions

All relationships in this module are application-enforced only. There are no database-level
foreign key constraints relevant to the staged source.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | System User | User Preference | *USRID -> MENUPRF | One-to-zero-or-one, read-only | Confirmed | SST888 chains User Preference on the logged-on user profile. If no record exists, the retrieved user number is set to zero. |
| R-002 | System Control | (selection screen / writer) | MENUCTL -> SCRN1 / SST889 | One-to-one, read-only | Confirmed | SST888 and SST889 chain the single System Control record and display its centred name, descriptions, and footer. |
| R-003 | Course Unit | Course | SGMCCUL1 -> SGMCCT | One-to-zero-or-one, application-enforced (chain by course number) | Confirmed | SST888 chains the course master on the selected unit's course number to confirm it exists (ERR,17 if missing). |
| R-004 | Store | Active Student Extract Record | TBLSTR <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by store) | Confirmed (usage) | SST889 chains the store master on each extract record's store field (SSNSTR) to resolve the short name. |
| R-005 | Base | Active Student Extract Record | SGMBSE <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by base number) | Confirmed (usage) | SST889 chains the base master on each extract record's base number (SSNBNM) to resolve the base name. |
| R-006 | Student Master | Active Student Extract Record | SSTMST <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by student number) | Confirmed (usage) | SST889 chains the student master on each extract record's student number (SSNSNM -> SSNUMB) to fetch gender/occupation. |
| R-007 | Student Movement | Active Student Extract Record | SSTMOV <- WRKSSN (per-run member) | One-to-many, application-enforced (chain by exit status) | Confirmed (usage) | SST889 chains the movement table on each extract record's exit status (SSNETX) to resolve the exit-status text. |
| R-008 | Active Student Extract Record | Extract CSV Output | WRKSSN (per-run member) -> WORKFILE (per-run member) | Many-to-one (each detail record produces one CSV row) | Confirmed (usage) | SST889 writes one detail row per WRKSSN record, plus a shared header row. There is no zero-skip test. |
| R-009 | School Selection / Course Unit Selection | background job scope | WRKDLC / WRKDPT (per-run members) | One-to-one per run | Confirmed | The chosen single store and course unit are written to per-run members and carried into the job by member name (passed as a parameter). |
| R-010 | Extract CSV Output | Download Message | WORKFILE <-> SGPOST1 | -- | Unable to determine | Both feed the e-mail (attachment and body), but no field-level relationship is provable from the staged source. |
| R-011 | Work File Query | Active Student Extract Record | WRKSSN1 / WRKSSN2 over WRKSSN (per-run member) | Query file view over the work file | Confirmed (unused) | SST889JQ opens WRKSSN1 (5 keys) and SST889J2 opens WRKSSN2 (6 keys, adds SSN002) around the writer calls and closes them after; no staged program performs a keyed read through them (BR-024). |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Per-run work members isolate concurrent runs | SST888CL creates WRKDLC/WRKDPT members during the interactive run; SST889JQ creates SGPOST1/WORKFILE/WRKSSN members for the job and re-overrides WRKDLC/WRKDPT. All overrides are cleared (DLTOVR FILE(*ALL)) and the members removed (ZAPMBR) at the end. The JQ-level WORKFILE removal is commented out (see R/BR-026); the detail branch removes its own WORKFILE member. |
| WRKDLC/WRKDPT are repurposed layouts | WRKDLC is the "Delivery Charge Work File" and WRKDPT is the "Vendor/Dept/Sub Dept as Key" layout; this module reuses a single key field of each to carry the selected store / course unit. |
| No locking in the interactive part | SST888 performs no update on any business file; it chains the masters read-only. WRKDLC/WRKDPT per-run members are the only files it writes (UNLCK used after the multi-school picker). |
| WRKSSN1/WRKSSN2 query files unused by staged programs | Both are opened and closed every run but no staged program reads through them (the writers read WRKSSN sequentially). The keys indicate the intended sort order; the purpose of the query files is Unable to determine from source code. |
| MENUPRF user number unused | The retrieved 5-digit user number is referenced only by the commented-out SGM527 sales-team check. |
| Legacy *CGIRX written every detail run | SST889 still emits each detail row to the base *CGIRX file (member management commented out), a side effect outside per-run isolation (BR-026). |
| File definitions missing from staging | MENUPRF, WRKSSN, WORKFILE, SGPOST1, STCMST, and *CGIRX definitions are not staged; TBLSTR, SGMCCUL1, SGMCCT, SGMBSE, SSTMST, SSTMOV, WRKDLC, WRKDPT, SGMCLS, and SGMCUF definitions are staged in _SUBPROGRAMS. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| WRKSSN populator not staged | SST890 fills the per-run WRKSSN member (defines "active student" for the month/school/unit); it is not staged. | The source data and population filters for every CSV value cannot be confirmed |
| Summary writer not staged | SST115 writes the summary CSV and uses its own WRKSSN2 key (adds SSN002); it is not staged. | The summary CSV layout and the meaning of SSN002 are Unable to determine from source code |
| Email / CSV helpers not staged | DEV567, DEV584, DEV568, SMLFTPC1 are absent; recipient semantics (menu options 200/214) are undocumented. | Delivery behaviour is Unable to determine from source code |
| WORKFILE / SGPOST1 / STCMST / *CGIRX definitions not staged | Only the SST889 O-spec (512-byte detail rows, 258-byte *CGIRX rows) and the CPYTOIMPF parameters prove the output shape. | ERD attributes for the output/message/legacy files are limited to what usage proves |
| Dead detail CSV columns | Several detail columns (Level, Type, Crse Fee, Tuition Fee, Entry Sts, Day, StrTime, EndTime, Tchr#, Teacher Name, Tchr JDate, Unit Description) are blank/zero because their lookups are commented out (BR-025). | Migration must decide to restore the lookups or drop the columns |
| Unused keyed query files | WRKSSN1/WRKSSN2 are opened and closed every run but no staged program uses them (BR-024). | Migration should decide whether the keyed access is intended or remove it |
| Legacy *CGIRX output | The base file is written on every detail run outside per-run isolation (BR-026). | A storage/side-effect hazard for migration |
| No database-level integrity | As with the rest of this system, all relationships are application-enforced only. | Migration must re-implement any checks in the target |

---

*End of SST888 ERD (Business View v2.0)*
*Staged definitions referenced: 01_SOURCE_FILE\_SUBPROGRAMS\ (TBLSTR, SGMCCUL1, SGMCCT, SGMBSE, SSTMST, SSTMOV, WRKDLC, WRKDPT, SGMCLS, SGMCUF)*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\SST888_Active_Student_Extract_Download\*
*Document standard: Business View v2 | December 2026*
