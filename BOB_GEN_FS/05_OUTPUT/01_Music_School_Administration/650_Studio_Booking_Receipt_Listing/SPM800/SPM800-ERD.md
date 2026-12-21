# Studio Booking Receipt Listing
## Entity Relationship Diagram (Business View)
> **Module:** Studio Booking Receipt Listing (SPM800CL / SPM800)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** MENUCTL, OPTIONS, OPTIONX, SPM800FM (display)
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
| School User | via SGM580 (user profile) | User profile name | The signed-in user; authorisation gate and owner of the print request |
| Menu Control | MENUCTL | Control key | Chained at start-up; no staged field usage |
| System Option | OPTIONS | Option number (8228) | Batch job queue name for the print job (read by MENU16) |
| Year Range Option | OPTIONX | Option number (9911 / 9912) | Allowed from-year and to-year for date validation (read by DAT506) |
| Print Run Request | in-session screen data | n/a (not stored) | The user's selection: print year/month, run at date, run at time |
| Batch Print Job | job entry SPM801JQ | Job name SPM801JQ | The submitted job carrying user number and year/month |
| Job Queue | named by option 8228 | Job queue name | Target queue for the batch print job |
| Studio Receipt Listing | report produced by SPM801JQ | n/a (not staged) | The printed output; layout "Unable to determine from source code." |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER ||--|| PRINT_RUN_REQUEST : "submits"
    PRINT_RUN_REQUEST ||--o| BATCH_PRINT_JOB : "requests"
    BATCH_PRINT_JOB }o--|| JOB_QUEUE : "queued on"
    SYSTEM_OPTION ||--o| JOB_QUEUE : "names"
    BATCH_PRINT_JOB ||--o| STUDIO_RECEIPT_LISTING : "produces"
    PRINT_RUN_REQUEST }o--|| YEAR_RANGE_OPTION : "checked against"
    MENU_CONTROL ||--o| PRINT_RUN_REQUEST : "chained at start"

    SCHOOL_USER {
        string UserProfile
        numeric InternalNumber
        numeric AccessLevel
        numeric SchoolNumber
    }
    MENU_CONTROL {
        string ControlKey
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
        numeric PrintYearMonth
        date RunAtDate
        time RunAtTime
        string CommandKey
    }
    BATCH_PRINT_JOB {
        string JobName
        numeric UserInternalNumber
        numeric PrintYearMonth
        date ScheduleDate
        time ScheduleTime
    }
    JOB_QUEUE {
        string JobQueueName
    }
    STUDIO_RECEIPT_LISTING {
        string Description
    }
```

## 3. Entity Definitions

### 3.1 School User (via SGM580)

| Field | Type | Business meaning |
|---|---|---|
| &ASUSR / user profile | Char | Signed-in user (RTVUSRPRF); passed to SGM580 with group 'SCH', minimum level 1, program 'SPM800' |
| &INNBR / Internal number | Numeric | School user internal number; returned by SGM580, passed into SPM800 and to the batch job |
| &USRLVL / User level | Numeric | User's access level returned by SGM580 |
| &STRNUM / School number | Numeric | User's school number returned by SGM580 |
| &SPELVL / Special level | Numeric | Special level returned by SGM580 |
| &CANCOD / Cancel code | Char | 'OK' = authorised; any other value ends the controller |

### 3.2 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Record chained at start-up (chain error 99 unhandled); no field value is used in the staged listing |

### 3.3 System Option (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option 8228 | Numeric | Menu option number looked up by MENU16 |
| CTLQAL / Job queue name | Char (10) | Alpha value used by the controller as the SBMJOB job queue name |

### 3.4 Year Range Option (OPTIONX)

| Field | Type | Business meaning |
|---|---|---|
| Option 9911 | Numeric | From-year control record; value (CTLQNV) = minimum allowed year |
| Option 9912 | Numeric | To-year control record; value (CTLQNV) = maximum allowed year |

Used by DAT506 when validating the print year/month and the run at date.

### 3.5 Print Run Request (in-session screen data)

| Field | Type | Business meaning |
|---|---|---|
| YYMM | Numeric (6) | Print year/month in YYYYMM form (screen field, staged DDS codes it blocked; supplied by the controller at zero) |
| XXRUND | Numeric (8) | Run at date in DDMMYYYY; pre-filled with the system date |
| XRUNTM | Numeric (6) | Run at time in HHMMSS; pre-filled with zero |
| XCMDKY | Char (2) | Command key returned to the controller: 'KA' = Return, 'KG' = Accept Print |

### 3.6 Batch Print Job (SPM801JQ)

| Field | Type | Business meaning |
|---|---|---|
| Job name | Char | SPM801JQ (fixed in the controller) |
| PARM 1 (INNBRC) | Char (5) | School user internal number |
| PARM 2 (YYMMC) | Char (6) | Print year/month |
| SCDDATE | Char (6) | Scheduled date (DDMMYY) -- only when run date and time are both non-zero |
| SCDTIME | Char (6) | Scheduled time (HHMMSS) -- only when run date and time are both non-zero |

### 3.7 Job Queue

| Field | Type | Business meaning |
|---|---|---|
| Job queue name | Char (10) | Taken from system option 8228 via MENU16; blank if the option record is missing |

### 3.8 Studio Receipt Listing (report)

| Field | Type | Business meaning |
|---|---|---|
| Description | Char | Printed studio booking receipt listing for the selected year/month; layout and content produced by SPM801JQ -- "Unable to determine from source code." (not staged) |

## 4. Relationship Descriptions

- **SCHOOL_USER -- PRINT_RUN_REQUEST:** the authorised school user is the origin
  of the run request; the authorisation result (internal number, cancel code)
  gates everything, and the internal number later travels with the batch job.
- **PRINT_RUN_REQUEST -- BATCH_PRINT_JOB:** on Cmd 07 acceptance the in-session
  selection becomes one batch job; only the user number and the year/month are
  passed as job parameters, the run date/time serve only to schedule the job.
- **SYSTEM_OPTION -- JOB_QUEUE:** option 8228 names the batch job queue the job
  is submitted to; the option is data-driven and not visible in the staged
  source.
- **BATCH_PRINT_JOB -- JOB_QUEUE:** the job SPM801JQ is placed on the queue,
  either immediately or at the scheduled date/time.
- **BATCH_PRINT_JOB -- STUDIO_RECEIPT_LISTING:** the batch program produces the
  listing; its layout is outside the staged source.
- **PRINT_RUN_REQUEST -- YEAR_RANGE_OPTION:** the print year/month (and the run
  at date) are validated against the from/to year options 9911/9912 by DAT506.
- **MENU_CONTROL -- PRINT_RUN_REQUEST:** the menu control file is chained at
  start-up before the first screen; no staged field usage is visible.

## 5. Key Design Notes

- This module stores nothing: it reads control options and converts a one-screen
  selection into a queued batch job. All "entities" other than the option and
  control files are either session data or job-queue artifacts.
- Entity names in the diagram are business terms; physical file names appear in
  the overview table and definitions only, per the Business View v2 standard.
- The report itself (studio booking receipt listing) is produced by the batch
  program SPM801JQ, which is not staged; the report entity is therefore
  descriptive only.
- The display file SPM800FM contributes the one-screen input surface (record
  SCRN1); it is a presentation object, not a stored entity.

## 6. Known Gaps and Migration Notes

- SPM801JQ is not staged; the report layout, printer routing, and any files it
  reads or writes are "Unable to determine from source code."
- The file definitions (DDS) for MENUCTL, OPTIONS and OPTIONX are not staged in
  this folder; only the records referenced by the staged code (control key,
  option 8228, options 9911/9912) are documented.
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
| 2.0 | December 2026 | Business View v2 -- generated from staged SPM800CL.CLP, SPM800.RPG, SPM800FM.DSPF |
