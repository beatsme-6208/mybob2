# Student Class Act Cnt & GIRO Sts

## Entity Relationship Diagram (Business View)

> **Module:** Student Class Act Cnt & GIRO Sts (SST969CL / SST969)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SST969FM (display file, not an entity), TBLSTR, WRKDLC, MENUPRF, MENUCTL, OPTIONS (read via MENU16), SCHUAL, TBLSTX, MBRROLL (referenced through the called utilities)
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER_PROFILE | MENUPRF | User profile | Maps the signed-in AS/400 profile to the internal user number used by the school authority check; key source of the "user number" carried into every authority test |
| SCHOOL | TBLSTR | Store number | School / store master: proves an entered school exists and supplies its name |
| SCHOOL_SELECTION | WRKDLC (one member per run) | Billing store, billing department | Scratch list of the schools this run must cover; written by SST969 (single school) or by the multi-select utility (several schools); read by the batch job |
| MEMBER_ROLL | MBRROLL (read and updated by MBRGET) | Unable to determine from source code | Hands out the next work-file member name so each run gets a private selection list |
| SCHOOL_AUTHORITY | SCHUAL (read by SGM527) | User number, school number | Backs the "you are not authorised to access this school" check |
| SCHOOL_STATUS | TBLSTX (read by SGM527 and SST632) | Unable to determine from source code | School extension data holding the active-school flag consulted by the authority check and the multi-select utility |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; its two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS (read via MENU16) | Option number | Option 8228 names the print job queue for the listing job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: multi-selection flag, year/month, selection-list member, schedule, job queue |
| STUDENT_CLASS_ACTIVITY | Unable to determine from source code | Unable to determine from source code | The class-level active student counts the batch job lists for the requested year/month |
| STUDENT_GIRO_STATUS | Unable to determine from source code | Unable to determine from source code | The GIRO / direct-debit payment status of students the batch job lists |

Note: this module writes no master or transactional data. Its only physical
writes are the per-run selection records in WRKDLC (plus the scratch member
itself, added by the controller and deleted again on cancel) and the
member-number roll advanced by MBRGET.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PROFILE ||--o{ SCHOOL_SELECTION : "user's accepted run records the schools"
    SCHOOL ||--o{ SCHOOL_SELECTION : "each selected school is validated against the school master"
    USER_PROFILE ||--o{ SCHOOL_AUTHORITY : "holds school access rights for"
    SCHOOL ||--o{ SCHOOL_AUTHORITY : "is granted to users by"
    SCHOOL ||--|| SCHOOL_STATUS : "carries active status in"
    MEMBER_ROLL ||--o{ SCHOOL_SELECTION : "assigns a private member to each run"
    USER_PROFILE ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    SCHOOL_SELECTION ||--o{ STUDENT_CLASS_ACTIVITY : "selected schools scope the class rows read by the batch job"
    REPORT_JOB_REQUEST ||--o{ STUDENT_CLASS_ACTIVITY : "year and month scope the class rows read by the batch job"
    STUDENT_CLASS_ACTIVITY ||--o{ STUDENT_GIRO_STATUS : "counts relate to students whose payment status is listed"

    USER_PROFILE {
        string USER_PROFILE PK
        numeric INTERNAL_USER_NO
        string DEFAULT_MENU
        numeric DEFAULT_GL_COMPANY
    }

    SCHOOL {
        numeric SCHOOL_NO PK
        string SCHOOL_NAME
        numeric REGION_NO
        string STORE_TYPE
    }

    SCHOOL_SELECTION {
        numeric BILLING_STORE PK
        numeric BILLING_DEPT PK
        numeric TOTAL_CHARGES
    }

    MEMBER_ROLL {
        string MEMBER_NAME
    }

    SCHOOL_AUTHORITY {
        numeric USER_NO PK
        numeric SCHOOL_NO PK
    }

    SCHOOL_STATUS {
        numeric SCHOOL_NO PK
        string ACTIVE_FLAG
    }

    MENU_CONTROL {
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    SYSTEM_OPTION {
        numeric OPTION_NO PK
        string OPTION_VALUE
    }

    REPORT_JOB_REQUEST {
        string MULTI_SELECT_FLAG
        string YEAR_MONTH
        string SELECTION_MEMBER
        string SCHEDULE_DATE
        string SCHEDULE_TIME
        string JOB_QUEUE
    }

    STUDENT_CLASS_ACTIVITY {
        string RECORD_LAYOUT
    }

    STUDENT_GIRO_STATUS {
        string RECORD_LAYOUT
    }
```

STUDENT_CLASS_ACTIVITY and STUDENT_GIRO_STATUS each carry a single placeholder
attribute: their physical files and layouts are not staged, so no field names
are claimed (see section 6).

---

## 3. Entity Definitions

### 3.1 USER_PROFILE (MENUPRF)

Menu profile file: one row per AS/400 user profile. Chained by the signed-in
profile at program start to obtain the internal user number; a user with no
row here keeps user number 0. Available (CTLSRC); file definition staged
(MENUPRF.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | char 10 | AS/400 user profile (the key; matched to the signed-in user) |
| MENUSR | numeric 5 0 | Internal user number -- the value used in every school authority test |
| MENDEF | char 6 | Default menu (not used by this module) |
| MENJBD | char 10 | Default job description (not used) |
| MENPRQ | char 10 | Override output queue (not used) |
| MENUJQ | char 10 | User's override job queue (not used -- the controller takes the job queue from system option 8228, not from here) |
| MENCMP | numeric 3 0 | Default general ledger company (not used) |

### 3.2 SCHOOL (TBLSTR)

School / store master ("MMS Store Table"). Read by the school check and by the
multi-select utility. Definition staged (TBLSTR.pf in _SUBPROGRAMS, key
STRNUM).

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric 3 0 | School / store number (the key tested on entry) |
| STRNAM | char 30 | School name (echoed on the screen when the school is found) |
| REGNUM | numeric 3 0 | Region number (not used by this module) |
| STRTYP | char 1 | Store type (not used by this module) |
| (other fields) | as staged | Address, phone, retail and financial attributes present in the staged definition but not referenced by this module |

### 3.3 SCHOOL_SELECTION (WRKDLC, one member per run)

School-selection scratch list. The controller creates a fresh member, adds it
and overrides the file to it; the screen program adds the single entered
school, or the multi-select utility writes the marked schools; the batch job
is handed the member name. Definition staged (WRKDLC.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | numeric 3 0 | Billing store -- holds the selected school number |
| WDEPT | numeric 3 0 | Billing department -- left at zero by this module |
| WCHARG | numeric 9 2 | Total charges (work field of the file's original delivery-charge purpose; not used here) |
| WCAMTD / WCAMTT / WCAMTO | numeric 9 2 | Type D / T / O charge amounts (not used here) |

### 3.4 MEMBER_ROLL (MBRROLL, accessed through MBRGET)

Roll file from which the next member name is taken and written back, so that
concurrent runs each receive a distinct WRKDLC member. Behaviour known from
the staged MBRGET source (chain the roll, add one to the stored counter, build
the name with a leading M, then add or update the roll row). File definition:
Not found (definition not staged).

| Field | Type | Business meaning |
|---|---|---|
| MEMBER_NAME | char 8 | Generated work-file member name (M plus a running number) |
| (key and counter fields) | Unable to determine from source code | The roll's key field and stored counter are not visible without the file definition |

### 3.5 SCHOOL_AUTHORITY (SCHUAL, read through SGM527)

School access authority records keyed by internal user number and school
number; the shared authority program SGM527 chains this pair and also consults
the school status and sales-team/staff data before answering 'Y' or not. File
definition staged (SCHUAL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_NO | numeric 5 0 | Internal user number |
| SCHOOL_NO | numeric 3 0 | School the user may access |
| (other fields) | Unable to determine from source code | Field names within SCHUAL are not referenced by this module's staged source |

### 3.6 SCHOOL_STATUS (TBLSTX, read through SGM527 and SST632)

School extension data carrying the active-school flag checked by the authority
program and by the multi-select utility. Definition: Not found (not staged);
its role is documented from the staged SGM527 / SST632 sources and the
_SUBPROGRAMS README.

| Field | Type | Business meaning |
|---|---|---|
| SCHOOL_NO | numeric | School the row describes (Unable to determine from source code -- field name not visible) |
| ACTIVE_FLAG | char 1 | Active-school indicator consulted before access is granted |

### 3.7 MENU_CONTROL (MENUCTL)

Menu control file. Opened, chained and closed at program start; no MENUCTL
field is referenced by name in the staged program, except that the two
same-named control lines (CTLCTR, CTLSCR) are merged with the display-file
fields of the same names and fill the two screen control lines. Available
(CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| CTLCTR | char 40 | First screen control line (row 1, reverse video) |
| CTLSCR | char 78 | Second screen control line (row 21) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged definition but not referenced by this module |

### 3.8 SYSTEM_OPTION (OPTIONS, read via MENU16)

System options table read through the shared option-lookup program MENU16
(staged with real content in the SST930 module folder). Definition staged
(OPTIONS.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| OPTION_NO | numeric | Option number; 8228 = print job queue name for the listing job (per the controller comment) |
| OPTION_VALUE | char 10 | The option-table value stored into the job-queue variable (in the staged MENU16 source the field stored is the one labelled alarm-queue-name) |

The business meaning of option 8228 is maintained outside this module's source.

### 3.9 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SST970JQ.
No record is written to any file; the values travel as job parameters plus the
job schedule attributes, alongside the WRKDLC member that carries the school
scope.

| Field | Type | Business meaning |
|---|---|---|
| MULTI_SELECT_FLAG | char 1 | 'Y' = restrict the listing to the schools in the selection list (single school entered or multi-selected); 'N' = all authorized schools |
| YEAR_MONTH | char 6 | The reporting year and month as entered (YYYYMM) |
| SELECTION_MEMBER | char 8 | Name of this run's WRKDLC member holding the selected schools |
| SCHEDULE_DATE | char 6 | Job start date (only when a schedule is given) |
| SCHEDULE_TIME | char 6 | Job start time (only when a schedule is given) |
| JOB_QUEUE | char 10 | Target print job queue name (from option 8228) |

### 3.10 STUDENT_CLASS_ACTIVITY (physical file Unable to determine from source code)

The class-level records holding the active student counts that the listing
reports for the requested year/month and school scope. Read only by SST970JQ,
whose source is not staged, so the file name and layout are Unable to
determine from source code. The single diagram attribute RECORD_LAYOUT is a
placeholder, not a field claim.

### 3.11 STUDENT_GIRO_STATUS (physical file Unable to determine from source code)

The GIRO / direct-debit payment status of the students shown alongside the
class active counts. Same status as 3.10: name and layout Unable to determine
from source code.

---

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER_PROFILE -- SCHOOL_AUTHORITY | One-to-many | The internal user number from the menu profile drives the school authority lookup performed for an entered school and inside the multi-select utility |
| SCHOOL -- SCHOOL_AUTHORITY | One-to-many | Each school appears in the authority records of the users entitled to it |
| SCHOOL -- SCHOOL_STATUS | One-to-one | The active-school flag consulted by the authority and multi-select checks belongs to the school |
| USER_PROFILE -- SCHOOL_SELECTION | One-to-many | Each accepted run writes the chosen schools of that user into its own private WRKDLC member |
| SCHOOL -- SCHOOL_SELECTION | One-to-many | Every selection record names one school; a single-entered selection must already have passed the existence and authority checks |
| MEMBER_ROLL -- SCHOOL_SELECTION | One-to-many | The roll assigns a distinct member (a distinct selection list) to each run |
| USER_PROFILE -- REPORT_JOB_REQUEST | One-to-many | Each Accept creates one report job request for that user |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| SCHOOL_SELECTION -- STUDENT_CLASS_ACTIVITY | One-to-many | When the scope flag is Y, the selected schools scope the class rows the batch job reads (the files themselves are not staged) |
| REPORT_JOB_REQUEST -- STUDENT_GIRO_STATUS | One-to-many | The requested year/month and school scope determine the GIRO / direct-debit statuses the batch job lists |

---

## 5. Key Design Notes

1. **Request plus scratch list.** Unlike the pure request-and-submit listing
   modules in this family (for example SPM798, S651), this module writes a
   physical selection list: the controller creates a private WRKDLC member,
   the screen or the multi-select utility fills it, and the member name is
   passed to the batch job. Cancel deletes the member; an accepted run leaves
   it for the batch job to consume.
2. **The scratch file is borrowed.** WRKDLC is a delivery-charge work file
   (fields for charge amounts) reused by this module and its siblings purely
   for its store-plus-department key; only the store field carries meaning
   here.
3. **The batch job owns the data access.** All reading of class activity and
   GIRO status data happens in SST970JQ, which is not staged; both entities
   are shown as logical consumers with undetermined layouts.
4. **Job queue target is external configuration.** The value of system option
   8228 (read via MENU16) determines the batch job queue; it is maintained
   outside this module's source. The user-specific job queue field on the menu
   profile (MENUJQ) is deliberately not used by the controller.
5. **Two-level authorization.** An entry gate (SGM580, user group 'SCH',
   minimum level 1, program 'SST969') plus a per-school test (SGM527 against
   the school authority and school status data). In blank-scope mode only the
   entry gate runs in this module; row-level scoping is the batch job's
   concern and cannot be verified.
6. **No referential integrity anywhere.** Every lookup (menu profile, school
   master, authority, option table, member roll) is an unenforced chain; all
   validation in the module is user-input validation on the screen.

---

## 6. Known Gaps and Migration Notes

- **SST970JQ is not staged.** The physical class-activity and GIRO status
  files, their layouts, the active-count rule, the GIRO/direct-debit status
  rule and the school scoping of the listing cannot be documented; the
  STUDENT_CLASS_ACTIVITY and STUDENT_GIRO_STATUS entities are therefore
  placeholders (Unable to determine from source code).
- **DATGET and DATCHG are staged as 3-line placeholders** (treated as Not
  found for this build); the system-date fetch/conversion behaviour they
  provide is inferred, not verifiable from staged source.
- **Staged file definitions:** TBLSTR.pf, WRKDLC.pf, MENUPRF.pf, MENUCTL.pf,
  SCHUAL.pf and OPTIONS.pf are staged in _SUBPROGRAMS; TBLSTX and MBRROLL are
  not staged; SST969FM.DSPF is staged with this module.
- **Menu control key:** the file is opened, chained and closed at start, but
  no key field is visible in the staged definition and the chain failure is
  not handled; the key used is Unable to determine from source code.
- **Member roll key:** as noted in 3.4, the roll's own key and counter fields
  are not determinable without MBRROLL.
- **Migration notes:** on a modern platform this module becomes a thin request
  form plus a scheduled batch submission, with the scratch member replaced by
  a session or parameter table; the shared date utilities (DATGET, DATCHG,
  DATE10, DAT505, DAT506, DAT507, SGM525, IDATE) map to native date/time
  handling, the option-8228 job-queue lookup to a configuration setting, and
  the school authority check to an entitlement service.

---

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SST969CL_Student_Class_Act_Cnt_GIRO_Sts and the shared utilities in 01_SOURCE_FILE\_SUBPROGRAMS); Business View v2 standard |
