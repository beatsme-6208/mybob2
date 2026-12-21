# Tchr Estimate Class Commission Rpt

## Entity Relationship Diagram (Business View)

> **Module:** Tchr Estimate Class Commission Rpt (STC788CL / STC788)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUPRF, MENUCTL, OPTIONS (read via MENU16), OPTIONX (read by the year-range validator DAT506); STC788FM is a display file, not an entity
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
| USER | MENUPRF | User profile (MENPRF, char 10) | The signed-in user's profile row, chained at start-up; the internal user number is read and never used, and the profile row's job queue / output queue values are not used by this controller |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start-up; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS (via MENU16) | Question number (CTLQS#) | Option 8228 supplies the print job queue the report job is submitted to |
| VALID_YEAR_RANGE | OPTIONX (read by DAT506, which this module calls) | Two control rows (from-year, to-year) | Bounds the years accepted for the payment dates and the schedule date |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted request: payment date from, payment date to, plus job schedule attributes and the target job queue |
| TEACHER_CLASS_COMMISSION | Unable to determine from source code | Unable to determine from source code | The teacher / class / commission records the batch job STC789JQ lists for the requested payment date range |

Note: this module writes no data file. The only "record" it creates is the
parameter set (REPORT_JOB_REQUEST) handed to the batch job, together with the
job's schedule attributes and target queue.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| MENU_CONTROL : "control record read once when the screen starts"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accepted run"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    VALID_YEAR_RANGE ||--o{ REPORT_JOB_REQUEST : "bounds the payment and schedule years accepted"
    REPORT_JOB_REQUEST ||--o{ TEACHER_CLASS_COMMISSION : "payment date range scopes the commission records read"

    USER {
        string USER_PROFILE PK "user profile id"
        string DEFAULT_MENU
        string DEFAULT_JOB_DESCRIPTION
        string OVERRIDE_OUTPUT_QUEUE
        string USER_OVERRIDE_JOB_QUEUE
        numeric DEFAULT_GL_COMPANY
        numeric INTERNAL_USER_NO
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "centred system name"
        string CONTROL_LINE_2 "screen name line"
        string SHORT_NAME
    }

    SYSTEM_OPTION {
        numeric QUESTION_NO PK
        string DESCRIPTION
        numeric NUMERIC_VALUE
        string ALPHA_VALUE "job queue name for option 8228"
    }

    VALID_YEAR_RANGE {
        numeric FROM_YEAR
        numeric TO_YEAR
    }

    REPORT_JOB_REQUEST {
        string PAYMENT_DATE_FROM "YYYYMMDD"
        string PAYMENT_DATE_TO "YYYYMMDD"
        string SCHEDULE_DATE "job start date, only when booked"
        string SCHEDULE_TIME "job start time, only when booked"
        string JOB_QUEUE
    }

    TEACHER_CLASS_COMMISSION {
        string RECORD_LAYOUT "placeholder - file not staged"
    }
```

The single attribute of TEACHER_CLASS_COMMISSION is a placeholder: the physical
file and its layout are not staged, so no field names are claimed (see section
6). VALID_YEAR_RANGE is drawn from the behaviour of the year-range validator
this module calls; the physical definition of OPTIONX is not staged.

## 3. Entity Definitions

### 3.1 USER (MENUPRF)

User profile table. The screen program reads the signed-in AS/400 user ID from
the job's system data area fields and chains this keyed file with it at
start-up; a hit copies the internal user number, a miss sets it to zero. The
value is not used again, and the row's own job-queue and output-queue settings
are not consulted by this controller (which takes the queue from system option
8228 instead). Available (CTLSRC); file definition staged (MENUPRF.pf in
_SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_PROFILE (MENPRF) | char 10 (key) | The user profile id being looked up |
| DEFAULT_MENU (MENDEF) | char 6 | The user's default menu (not used by this module) |
| DEFAULT_JOB_DESCRIPTION (MENJBD) | char 10 | The user's default job description (not used here) |
| OVERRIDE_OUTPUT_QUEUE (MENPRQ) | char 10 | The user's override output queue (not used here) |
| USER_OVERRIDE_JOB_QUEUE (MENUJQ) | char 10 | The user's override job queue (not used here; option 8228 wins) |
| DEFAULT_GL_COMPANY (MENCMP) | packed 3 0 | The user's default G/L company (not used here) |
| INTERNAL_USER_NO (MENUSR) | packed 5 0 | The internal user number; read into the program and never referenced again |

### 3.2 MENU_CONTROL (MENUCTL)

Menu control file. Opened, chained once (conditionally, with an untested
failure indicator) and closed at program start-up; the record's two same-named
control lines (CTLCTR, CTLSCR) merge with the display-file fields of the same
names and fill the two screen control lines. No other field is referenced by
this module, and the chain key is not visible in the staged definition.
Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CONTROL_LINE_1 (CTLCTR) | char 40 | First screen control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Second screen control line (row 22) |
| SYSTEM_NAME (CTLNAM) | char 40 | Present in the staged definition; not referenced by this module |
| SHORT_NAME (CTLSHT) | char 10 | Present in the staged definition; not referenced by this module |
| FASTPATH_USER_1..5 (CTLUS1-5) | char 10 each | Present in the staged definition; not referenced by this module |

### 3.3 SYSTEM_OPTION (OPTIONS, read via MENU16)

System options table, read by the shared option-lookup program MENU16 that the
controller calls with question number 8228. MENU16 chains OPTIONS on the
question number and returns description, status, numeric value, edit code and
alpha value; the controller uses the alpha value as the job queue name. File
definition staged (OPTIONS.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| QUESTION_NO (CTLQS#) | packed 4 0 (key) | Question number; 8228 = the job queue used for this report job (per the controller comment "RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ") |
| DESCRIPTION (CTLQDS) | char 60 | Option description (returned, not used) |
| STATUS (CTLQST) | char 1 | Option status (returned, not used) |
| NUMERIC_VALUE (CTLQNV) | packed 10 3 | Numeric option value (returned, not used) |
| EDIT_CODE (CTLQED) | char 1 | Edit code (returned, not used) |
| ALPHA_VALUE (CTLQAL) | char 10 | The option's alpha value: the print job queue name the report job is submitted to |

The business meaning and maintenance of option 8228 sit outside this module's
source.

### 3.4 VALID_YEAR_RANGE (OPTIONX, read by the called validator DAT506)

The control table from which the shared year-range validator reads the earliest
and latest year the system accepts. Every date entered on this screen (payment
date from, payment date to, schedule run date) is checked against it, and the
validator's own message (naming the accepted range) is displayed on failure.
The physical definition of OPTIONX is not staged: file details are Unable to
determine from source code; the closely related OPTIONS.pf is staged.

| Field | Type | Business meaning |
|---|---|---|
| FROM_YEAR | numeric 4 | Earliest accepted year (read by the validator) |
| TO_YEAR | numeric 4 | Latest accepted year (read by the validator) |

### 3.5 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted request handed from the controller to the batch job STC789JQ. No
record is written to any file: the values travel as job parameters plus the job
attributes (queue, start date, start time).

| Field | Type | Business meaning |
|---|---|---|
| PAYMENT_DATE_FROM | char 8 | Payment date from, converted to YYYYMMDD by the screen program and passed to the job as an 8-character value |
| PAYMENT_DATE_TO | char 8 | Payment date to, YYYYMMDD, in the same calendar month as the from-date |
| SCHEDULE_DATE | char 6 | Job start date (YYYYMM), only used when a schedule date was entered |
| SCHEDULE_TIME | char 6 | Job start time (HHMMSS), only used when a schedule date was entered |
| JOB_QUEUE | char 10 | Target print job queue (the alpha value of system option 8228) |

Deliberately absent from the request: the requester's internal user number, any
school list, and the booked time as data (it is a job attribute only).

### 3.6 TEACHER_CLASS_COMMISSION (physical file Unable to determine from source code)

The teacher / class / commission records that the batch job STC789JQ reads and
lists as the estimated class commission payable for the requested payment date
range. The file is referenced only by a program whose source is not staged, so
its name, key, layout and the commission calculation behind the report are
Unable to determine from source code. The single diagram attribute
RECORD_LAYOUT is a placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- MENU_CONTROL | One-to-one (at start-up) | When the screen program starts it reads the menu control record once; its two same-named control lines populate the screen control lines. There is no data relationship between the two files |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each accepted run by a user creates one report job request; the request itself does not identify the user, because the internal user number is not passed to the job |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| VALID_YEAR_RANGE -- REPORT_JOB_REQUEST | One-to-many | The maintained from-year and to-year bound the years a request may carry (payment dates and schedule date) |
| REPORT_JOB_REQUEST -- TEACHER_CLASS_COMMISSION | One-to-many | The payment date range (from and to, one calendar month) scopes the commission records the batch job reads and prints |

## 5. Key Design Notes

1. **Pure request-and-submit module.** Nothing is written: no master update, no
   working file, no scratch member, no file overrides actually in force (the
   controller's override cleanup statement can never be reached). The only
   output of the interactive part is the job request.
2. **The batch job owns the data access.** Every read of teacher, class and
   commission data happens inside STC789JQ, which is not staged; the
   TEACHER_CLASS_COMMISSION entity is therefore a logical placeholder.
3. **A period, not a month code.** Unlike sibling listing modules that take a
   single year/month code, this module takes an explicit from/to payment date
   pair that must stay inside one calendar month; both dates are converted to
   YYYYMMDD before being passed to the job, so the job receives a date range.
4. **The job request is anonymous.** The internal user number is read from the
   user profile table at start-up and discarded, and no school scope travels
   with the request. Any restriction of the report to the requester's schools
   would have to be inside the unstaged batch job.
5. **Job queue target is external configuration.** The queue comes from system
   option 8228 (via MENU16). The user's own override job queue in the profile
   row is not used by this controller.
6. **No key or referential integrity is enforced anywhere.** The user profile
   chain, the control-record chain, the option lookup and the year-range lookup
   are all unenforced reads; all validation in the module is user-input
   validation on the screen.

## 6. Known Gaps and Migration Notes

- **STC789JQ is not staged.** The physical file(s) behind the report, their
  layouts, the commission calculation and the school scope of the listing
  cannot be documented; TEACHER_CLASS_COMMISSION is therefore a placeholder
  (Unable to determine from source code).
- **OPTIONX (year-range control table) is not staged** -- file details are
  Unable to determine from source code; only the behaviour visible through the
  staged validator DAT506 is documented.
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not found
  for this build); the system-date fetch/conversion behaviour they provide is
  inferred from standard usage, not verifiable from staged source.
- **Staged file definitions:** MENUPRF.pf, MENUCTL.pf and OPTIONS.pf are staged
  in _SUBPROGRAMS; STC788FM.DSPF is staged with this module. No other file
  definitions are involved in the staged source.
- **Menu control key:** MENUCTL is read as an externally described file and
  chained once; the staged definition shows no key field, so the key used for
  the chain is Unable to determine from source code.
- **Migration notes:** on a modern platform this module becomes a thin request
  form plus a scheduled batch submission. The user profile read, the option
  lookup and the year-range lookup map to configuration and reference data; the
  shared date utilities (DATGET, DATCHG, DATE10, DAT505, DAT506, DAT507,
  SGM525, IDATE) map directly to native date/time handling.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\STC788CL_Tchr_Estimate_Class_Commission_Rpt plus shared members in _SUBPROGRAMS); Business View v2 standard |
