# Studio RA To SI Adjustment Listing
## Entity Relationship Diagram (Business View)
> **Module:** Studio RA To SI Adjustment Listing (SPM118CL / SPM118)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPM118FM (display), MENUCTL, TBLSTR, MENUPRF, WRKDLC, OPTIONS, OPTIONX (via utilities), SCHUAL (via SGM527), MBRROLL (via MBRGET)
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
| School | TBLSTR | School number | Store/school master table; a typed school number is checked for existence here and the school name is displayed |
| School User Authority | SCHUAL (via SGM527) | User number + school code | User-to-school authority pairs; no record means authorised by default (per staged SGM527) |
| User Menu Preference | MENUPRF | User profile | Per-user preferences; the user number is used as part of the school table lookup key |
| Menu Control | MENUCTL | Control key (not explicit in staged code) | System/screen heading text chained at start-up; drives the screen heading fields |
| Work Selection | WRKDLC | Store number + department | Shared multi-member work file; a unique per-run member carries the selected school(s) to the batch job |
| System Option | OPTIONS | Option number (8228) | Batch job queue name for the print job (read by MENU16) |
| Year Range Option | OPTIONX | Option number (9911 / 9912) | Allowed from-year and to-year for date validation (read by DAT506) |
| Print Run Request | in-session screen data | n/a (not stored) | The user's selection: report month, report flags, school selection, run at date/time |
| Batch Print Job | job entry SPM119JQ (job name SDO_RACI) | Job name SDO_RACI | The submitted job carrying report month, report flags, school-scope flag, work file member name |
| Studio RA To SI Adjustment Listing | report produced by SPM119JQ | n/a (not staged) | The printed output; layout "Unable to determine from source code." |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL ||--o{ SCHOOL_USER_AUTHORITY : "restricted by"
    USER_MENU_PREFERENCE ||--o{ SCHOOL : "keys lookup for"
    SCHOOL_USER_AUTHORITY ||--o| PRINT_RUN_REQUEST : "gates school choice on"
    MENU_CONTROL ||--o| PRINT_RUN_REQUEST : "heads the screen for"
    PRINT_RUN_REQUEST ||--o| WORK_SELECTION : "stores schools in"
    PRINT_RUN_REQUEST ||--o| BATCH_PRINT_JOB : "requests"
    BATCH_PRINT_JOB }o--|| JOB_QUEUE : "queued on"
    SYSTEM_OPTION ||--o| JOB_QUEUE : "names"
    BATCH_PRINT_JOB ||--o| STUDIO_RA_TO_SI_LISTING : "produces"
    PRINT_RUN_REQUEST }o--|| YEAR_RANGE_OPTION : "checked against"

    SCHOOL {
        numeric SchoolNumber
        string SchoolName
        string ShortName
    }
    SCHOOL_USER_AUTHORITY {
        numeric UserNumber
        numeric SchoolCode
    }
    USER_MENU_PREFERENCE {
        string UserProfile
        numeric UserNumber
        string DefaultMenu
        string UsersJobQueue
        string DefaultJobDescription
    }
    MENU_CONTROL {
        string SystemNameCentered
        string ScreenName
        string ShortName
    }
    WORK_SELECTION {
        numeric StoreNumber
        numeric Department
        numeric TotalCharges
    }
    SYSTEM_OPTION {
        numeric OptionNumber
        string JobQueueName
    }
    YEAR_RANGE_OPTION {
        numeric OptionNumber
        numeric FromYear
        numeric ToYear
    }
    PRINT_RUN_REQUEST {
        numeric ReportYearMonth
        string Report1Flag
        string Report2Flag
        string SchoolScopeFlag
        date RunAtDate
        time RunAtTime
        string ReturnCommand
    }
    BATCH_PRINT_JOB {
        string JobName
        numeric ReportYearMonth
        string Report1Flag
        string Report2Flag
        string SchoolScopeFlag
        string WorkFileMember
        date ScheduleDate
        time ScheduleTime
    }
    JOB_QUEUE {
        string JobQueueName
    }
    STUDIO_RA_TO_SI_LISTING {
        string Report1DetailsBySchoolStudent
        string Report2SummaryBySchool
    }
```

## 3. Entity Definitions

### 3.1 School (TBLSTR)

Staged file definition text: "MMS Store Table". The program uses only the
key and the name fields.

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | Numeric (3) | School/store number; the key the user's typed school is looked up with |
| STRNAM | Char (30) | School/store name; displayed beside the typed number when found |
| (other fields) | various | Store master attributes (address, phone, region, flags...); not used by this module |

Note: the staged file definition carries a single key (school number), while
the program looks schools up with a two part key (user number plus school
number); see Known Gaps.

### 3.2 School User Authority (SCHUAL, via SGM527)

| Field | Type | Business meaning |
|---|---|---|
| User number | Char (50) | The user's internal number (from the user menu preference record) |
| School code | Char (30) | The school the authority entry applies to |

Per the staged SGM527: a user with no SCHUAL record is authorised by default;
a user with a record must pass the sales-team/staff chain test (TBLSTX with
the "is accessible school" flag) to be authorised.

### 3.3 User Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char (10) | User profile (key) |
| MENDEF | Char (6) | Default menu |
| MENJBD | Char (10) | Default job description |
| MENPRQ | Char (10) | Output queue override |
| MENUJQ | Char (10) | User's job queue override |
| MENCMP | Numeric (3) | Default G/L company |
| MENUSR | Numeric (5) | User number; used by the module as the first part of the school table lookup key |

### 3.4 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | Char (40) | System name |
| CTLCTR | Char (40) | System name centered; displayed at row 1 of the screen (same-named display field) |
| CTLSHT | Char (10) | Short name |
| CTLSCR | Char (78) | Screen name; displayed at row 22 of the screen (same-named display field) |
| CTLUS1-CTLUS5 | Char (10) | Fastpath user names 01-05; not used by this module |

### 3.5 Work Selection (WRKDLC)

Staged file definition text: "Delivery Charge Work File" (shared work file;
only the store number field is used by this module).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | Numeric (3) | Selected school number (single school mode) or each multi-selected school (SST632 mode); first key field |
| WDEPT | Numeric (3) | Billing department; second key field; not set by this module (initial value) |
| WCHARG | Numeric (9,2) | Total charges; not used by this module |
| WCAMTD | Numeric (9,2) | Type D charges; not used by this module |
| WCAMTT | Numeric (9,2) | Type T charges; not used by this module |
| WCAMTO | Numeric (9,2) | Type O charges; not used by this module |

The controller creates a unique member (MBRGET/ADDMBR) and overrides the file
to it for the run; the member name is passed to the batch job.

### 3.6 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 8228 | Numeric | Menu option number looked up by MENU16 |
| CTLQAL / Job queue name | Char (10) | Alpha value used by the controller as the SBMJOB job queue name |

### 3.7 Year Range Option (OPTIONX)

| Field | Type | Business meaning |
|---|---|---|
| Option 9911 | Numeric | From-year control record; value = minimum allowed year |
| Option 9912 | Numeric | To-year control record; value = maximum allowed year |

Used by DAT506 when validating the report month and the run at date. The
OPTIONX file definition is not staged; the option numbers are taken from the
staged DAT506 usage documented in sibling modules.

### 3.8 Print Run Request (in-session screen data)

| Field | Type | Business meaning |
|---|---|---|
| Report year/month | Numeric (6) | Report month in YYYYMM form (mandatory, not later than current month) |
| Report 1 flag | Char (1) | 'X' = include "Details by School,Student/Payee#" |
| Report 2 flag | Char (1) | 'X' = include "Summary By School" |
| School scope flag | Char (1) | 'Y' = school(s) selected (single or multi), 'N' = all authorised schools |
| Run at date | Numeric (8) | Run at date in DDMMYYYY; zero = immediate run |
| Run at time | Numeric (6) | Run at time in HHMMSS; zero = immediate run |
| Return command | Char (2) | 'KA' = Return, 'OK' = Accept Selections |

### 3.9 Batch Print Job (SPM119JQ, job name SDO_RACI)

| Field | Type | Business meaning |
|---|---|---|
| Job name | Char | SDO_RACI (fixed in the controller); program SPM119JQ |
| PARM 1 (report month) | Char (6) | Report month in YYYYMM form |
| PARM 2 (report 1 flag) | Char (1) | 'X' = include details report |
| PARM 3 (report 2 flag) | Char (1) | 'X' = include summary report |
| PARM 4 (school scope flag) | Char (1) | 'Y' = schools in the work file member, 'N' = all authorised schools |
| PARM 5 (work file member) | Char (8) | Unique WRKDLC member holding the selected school(s) |
| SCDDATE / SCDTIME | Char (6) | Scheduled date (DDMMYY) / time (HHMMSS) -- only when run date and time are both non-zero |

### 3.10 Studio RA To SI Adjustment Listing (report)

| Field | Type | Business meaning |
|---|---|---|
| Report 1 | layout | "Details by School,Student/Payee#" -- produced by SPM119JQ; "Unable to determine from source code." (not staged) |
| Report 2 | layout | "Summary By School" -- produced by SPM119JQ; "Unable to determine from source code." (not staged) |

## 4. Relationship Descriptions

- **SCHOOL -- SCHOOL_USER_AUTHORITY:** authority entries restrict which
  schools a user with SCHUAL records may select; a user with no entries is
  authorised by default (per staged SGM527).
- **USER_MENU_PREFERENCE -- SCHOOL:** the user number from the preference
  record is the first part of the two part key used to look the typed school
  up in the school table.
- **SCHOOL_USER_AUTHORITY -- PRINT_RUN_REQUEST:** when a single school is
  typed, the authority check (SGM527) gates the selection before acceptance.
- **MENU_CONTROL -- PRINT_RUN_REQUEST:** the menu control file is chained at
  start-up before the first screen; the system name centered and screen name
  fields are displayed via same-named display fields (the chain key is not
  explicit in the staged code).
- **PRINT_RUN_REQUEST -- WORK_SELECTION:** on acceptance, a single selected
  school is written to the per-run work file member (multi-selected schools
  are already there, written by the multi-school selector); a blank school
  writes nothing and passes the "all authorised schools" scope flag.
- **PRINT_RUN_REQUEST -- BATCH_PRINT_JOB:** on Cmd 07 acceptance the in-session
  selection becomes one batch job; the report month, report flags, school
  scope flag, and work file member name are passed as job parameters; the run
  date/time serve only to schedule the job.
- **SYSTEM_OPTION -- JOB_QUEUE:** option 8228 names the batch job queue the
  job is submitted to; the option is data-driven and not visible in the staged
  source.
- **BATCH_PRINT_JOB -- JOB_QUEUE:** the job SDO_RACI is placed on the queue,
  either immediately or at the scheduled date/time.
- **BATCH_PRINT_JOB -- STUDIO_RA_TO_SI_LISTING:** the batch program produces
  the listing; its layout is outside the staged source.
- **PRINT_RUN_REQUEST -- YEAR_RANGE_OPTION:** the report month (and the run at
  date) are validated against the from/to year options 9911/9912 by DAT506.

## 5. Key Design Notes

- This module stores no business data: it reads master/control files, converts
  a one-screen selection into a per-run work file member plus a queued batch
  job. All "entities" other than the master and option files are either
  session data or job-queue artifacts.
- The hand-off to the batch job is a shared multi-member work file (WRKDLC):
  per-run isolation comes from a unique member name (roll counter) plus a file
  override; the member name travels as a job parameter.
- Entity names in the diagram are business terms; physical file names appear
  in the overview table and definitions only, per the Business View v2
  standard.
- The report itself (studio RA to SI adjustment listing) is produced by the
  batch program SPM119JQ, which is not staged; the report entity is therefore
  descriptive only.
- The display file SPM118FM contributes the one-screen input surface (record
  SCRN1); it is a presentation object, not a stored entity.

## 6. Known Gaps and Migration Notes

- SPM119JQ is not staged; the report layout, printer routing, and any files it
  reads or writes are "Unable to determine from source code."
- The file definitions (DDS) for OPTIONS, OPTIONX, SCHUAL, and MBRROLL are not
  staged in this module's folder (OPTIONS.pf is staged elsewhere; OPTIONX,
  SCHUAL and MBRROLL are referenced only through the staged utility programs);
  only the records referenced by the staged code (option 8228, options
  9911/9912, user/school authority pairs, roll counter) are documented.
- The staged TBLSTR definition has a single key (school number) while the
  module looks schools up with a two part key (user number plus school
  number); the production key or keyed view is not visible in the staged
  source.
- The MENUCTL chain key is not explicit in the staged code; the heading text
  actually displayed is "Unable to determine from source code."
- The 'SYS' date format used with IDATE/DATCHG for the run date is defined in
  DATCHG, which is a staged stub; its exact six-digit layout is "Unable to
  determine from source code."

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM118CL.CLP, SPM118.RPG, SPM118FM.DSPF |
