# SEN525 -- School Enrolment Download ( 3 Years )
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**

| Metadata | Value |
|---|---|
| Module | S535 -- School Enrolment Download 3 Yrs |
| Primary Program | SEN525 (RPG, OPM) |
| Controller | SEN525CL (CLP) |
| Batch Job | SEN525JQ (CLP) -> SEN527, SEN529, SEN528 (all not staged) |
| Screen | SEN525FM (SCRN1) |
| Screen title (source) | "School Enrolment Download ( 3 Years )" (TTL,1) |
| Source library | BIBASSRC/SCSRC |
| Document standard | v2 Business View (md) |
| Version | 2.0 | December 2026 |

---

## Diagram Files

All diagrams in this document are embedded as Mermaid source blocks so the
document is self-contained in Markdown. A rendered image set
(`diagrams/fig1_process_flow.jpg`, `fig2_component_graph.jpg`,
`fig3_call_hierarchy.jpg`, `fig4_erd.jpg`) is produced separately by the
rendering step and is referenced by the [Diagram Index](#22-diagram-index).

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Type | Lines (approx) | Role |
|---|---|---|---|
| SEN525CL.CLP | CLP | 78 | Controller: authorization, screen call, job submission |
| SEN525.RPG | RPG (OPM) | 304 | Selection screen program (As-At month + derived 3-year period) |
| SEN525FM.DSPF | DDS | 78 | Selection display format (SCRN1) |
| SEN525JQ.CLP | CLP | 121 | Background job driver |
| SEN527 | (RPG) | -- | Enrolment data build part 1; source Not found |
| SEN529 | (RPG) | -- | Enrolment data build part 2; source Not found |
| SEN528 | (RPG) | -- | Report writer (WORKF999); source Not found |

### 1.2 Scope

In scope: the controller authorization (SGM580); the interactive screen with
its email gate (SGM670), As-At month validation, automatic 3-year period
derivation and schedule validation; and the background job driver (SEN525JQ)
that allocates work files, runs the three batch programs, exports the CSV and
emails the result.

Out of scope: SEN527/SEN529 (enrolment build) and SEN528 (report writer) --
source not found; the shared email/FTP utilities (DEV567/DEV568/DEV584/
SMLFTPC1); the email-check utility internals (SGM670 staged; file access out of
scope).

---

## 2. Program Overview

### 2.1 SEN525CL (Controller, CLP)

Retrieves the user profile (RTVUSRPRF) and calls SGM580 with category 'SCH',
the user ID, minimum level 1, the program name 'SEN525' and school/special
level outputs. If the authorization code is not 'OK' the program ends. It then
calls SEN525 passing From/To months (numeric), run-at date/time and a cancel
code. On 'KA' (return) it ends. On 'OK' it reads the background job queue name
from menu option 8228 (MENU16), converts the From/To months to text, and either
schedules the job (SCDDATE/SCDTIME) or submits it immediately (SCREEN1 label).
Both paths submit `CALL PGM(SEN525JQ) PARM(&WFRYMC &WTOYMC)` as JOB(SEN525JQ)
and display a job-submitted message via MSGJOBQ.

### 2.2 SEN525 (RPG -- selection screen)

Interactive screen program. Resolves the user (MENUPRF) and calls SGM670 to
check the user's email address (QDWNYN). On each FMT it handles: the email gate
(ERR,8), Cmd 01 (return -> 'KA'), As-At month validation (required ERR,1, valid
ERR,2, year range DAT506; the future-month check ERR,3 is commented out), the
3-year period derivation (To = As-At month; From = As-At month - 35 months with
month normalization and the month-00 boundary fix), run-at date/time
validation (ERR,4 to ERR,7), and Cmd 07 (accept -> 'OK').

### 2.3 SEN525JQ (Background job, CLP)

Allocates its own unique member (MBRGET inside the job), creates the enrolment
work file member (WRKERP), its logical file member (WRKERPL1 via ADDLFMBR) and
the output file member (WORKF999), and overrides all three as share. Calls
SEN527 (From/To), then SEN529 (From/To), then SEN528 (title) to build the data
and the report. Calls DEV567 to prepare the CSV, DEV584 for email parameters,
DEV568 twice to resolve the message file name (option 36) and the CSV
attachment name (option 37). Copies WORKF999 to the message file (CRLF) and
again to the CSV attachment (PC-ASCII, LF). Reads mail and attachment targets
from menu options 200 and 214 (MENU55) and calls SMLFTPC1 to deliver. Cleanup
removes overrides and the WRKERPL1/WRKERP members; the ZAPMBR for WORKF999 is
commented out (271224), so the output member is retained.

### 2.4 SEN525FM (Display File)

Single display record SCRN1: system date/time (output), "School Enrolment
Download ( 3 Years )" title (from TTL,1), As At Month (input, YYYYMM), Period
From and To (output, derived), Run at Date, Run at Time, error message line,
and command-key text (01 Return, 07 Accept Selections). The header TEXT carries
the copy-artifact "Event performance reporting selection screen".

### 2.5 SEN527 / SEN529 / SEN528 (NOT STAGED)

- SEN527 (enrolment build part 1): called by SEN525JQ with From/To months.
  Source not found. Rules: Unable to determine from source code.
- SEN529 (enrolment build part 2): called by SEN525JQ with From/To months.
  Source not found. Rules: Unable to determine from source code.
- SEN528 (report writer): called by SEN525JQ with a title parameter (blank in
  the CLP). Source not found. Report layout: Unable to determine from source
  code.

---

## 3. Functional Specification

### 3.1 Authorization and start-up (SEN525CL / SEN525)

- Controller: RTVUSRPRF, SGM580('SCH', user, min level 1, 'SEN525'); not
  authorized -> end.
- SEN525: chains MENUCTL for the header, MENUPRF to resolve the user (0 if not
  found), and SGM670 to set the email flag (QDWNYN). If not 'Y', ERR,8 is
  shown. INIT takes the title from TTL,1 and computes the system year-month
  (DATE10/DAT508/DAT507).

### 3.2 As-At month validation and period derivation

- As At Month required (zero -> ERR,1). Converted to a first-day date and
  validated as a real date (SGM525 -> ERR,2) and within supported year range
  (DAT506).
- Future-month check (WREPYM > WSYSYM -> ERR,3) is commented out (301224,
  "Temporary allow future month").
- Period derivation: WTOYM = WREPYM; WFRYM = WREPYM - 35; while the month
  portion > 12, subtract 88 (normalizes year/month); if the month portion lands
  on 00, subtract 88 once more (301122, "Amend month from compute error"). The
  result is a 36-month (3-year) window ending at the As At Month, shown on the
  screen (Period From / To, output only).

### 3.3 Schedule validation

- Run at Date/Time: if both zero, skip. If only one entered, ERR,4 (date) or
  ERR,6 (time). Otherwise validate the date (DAT505 century, IDATE validity ->
  ERR,4; DAT506 year -> ERRMSG; must not be before current date -> ERR,5) and
  the time (must not be zero when a date is present -> ERR,6; range
  000000-235959, minutes<=59, seconds<=59 -> ERR,7; if same day, must not be
  before current time -> ERR,7).

### 3.4 Accept and submit

- Cmd 07 (accept): CANCOD='OK'; the derived From/To months are returned to the
  controller.
- Controller reads job queue (option 8228), converts months to text, and
  submits SEN525JQ scheduled (if a run-at date/time) or immediately.

### 3.5 Batch build and report (SEN525JQ)

- SEN525JQ sets up its own work-file members, calls SEN527/SEN529 to build the
  enrolment data (WRKERP/WRKERPL1), calls SEN528 to write the report
  (WORKF999), exports message + CSV from WORKF999, and emails via SMLFTPC1.
  See section 2.3.

---

## 4. Logical Application Structure

```
SEN525CL (controller)
  |
  |-- RTVUSRPRF / SGM580            (authorization, SCH category)
  |-- SEN525 (selection screen RPG)
  |     |-- MENUPRF / MENUCTL       (user resolution, header)
  |     |-- SGM670                  (email gate, SYSEMP)
  |     |-- SGM525 / DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DAT508 / DATGET
  |
  |-- MENU16  (job queue lookup, option 8228)
  |-- SBMJOB -> SEN525JQ (background job)
  |     |-- MBRGET / ADDMBR / ADDLFMBR / OVRDBF  (WRKERP, WRKERPL1, WORKF999)
  |     |-- SEN527  (enrolment build 1)     [NOT STAGED]
  |     |-- SEN529  (enrolment build 2)     [NOT STAGED]
  |     |-- SEN528  (report writer)         [NOT STAGED]
  |     |-- DEV567 / DEV584 / DEV568  (export + email setup)
  |     |-- CPYTOIMPF (message + CSV from WORKF999)
  |     |-- MENU55  (mail/attachment targets, options 200/214)
  |     |-- SMLFTPC1 (FTP delivery)
  |     |-- ZAPMBR  (cleanup; WORKF999 retention commented out)
  |
  |-- MSGJOBQ (submission message)
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Controller authorizes the user (SGM580, 'SCH'/'SEN525', level 1); failure
   ends the program.
2. User opens the School Enrolment Download ( 3 Years ) screen; the email gate
   (SGM670) blocks acceptance until the user has an email address.
3. User enters the As At Month (YYYYMM); the screen derives and displays the
   Period From/To (36-month window ending at the As At Month).
4. User optionally enters a Run at Date/Time.
5. On Cmd 07 (Accept) the From/To months are returned; the controller looks up
   the job queue (option 8228) and submits one background job, now or at the
   scheduled time, then shows a job-submitted message.
6. In the background job: its own members are allocated (WRKERP, WRKERPL1,
   WORKF999); SEN527/SEN529 build the enrolment data; SEN528 writes the report.
7. WORKF999 is exported as the message file and the CSV attachment and emailed
   to the configured targets. Cleanup removes the work members; the output
   member is retained (271224).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Controller SGM580 authorization] --> B{Authorized?}
    B -->|no| Z1[End without screen]
    B -->|yes| C[Open screen, email gate SGM670]
    C --> D[Enter As At Month]
    D --> E{Validate email, month, schedule}
    E -->|invalid| F[Show error and re-enter]
    F --> E
    E -->|valid, Cmd 01| Z2[Cancel return]
    E -->|valid, Cmd 07| G[Derive 3-year period From To]
    G --> H[Look up job queue option 8228]
    H --> I{Run at date time present?}
    I -->|yes| J[Schedule background job]
    I -->|no| K[Submit background job now]
    J --> L[SEN525JQ allocates work members]
    K --> L
    L --> M[SEN527 and SEN529 build enrolment data]
    M --> N[SEN528 writes report to WORKF999]
    N --> O[Export message and CSV from WORKF999]
    O --> P[Email via SMLFTPC1 to targets 200 and 214]
    P --> Q[Cleanup; WORKF999 retained]
```

---

## 6. Decision Logic

| ID | Condition | Outcome | Source |
|---|---|---|---|
| D-01 | SGM580 code not 'OK' | End without screen | SEN525CL |
| D-02 | SGM670 email flag not 'Y' | ERR,8, block acceptance | SEN525 |
| D-03 | Cmd 01 pressed | CANCOD='KA', cancel | *INKA |
| D-04 | As At Month zero | ERR,1, lock | month validation |
| D-05 | As At Month invalid / out of year range | ERR,2 / DAT506 message | SGM525 / DAT506 |
| D-06 | As At Month > system month | (commented out; future months allowed) | SEN525 (30124) |
| D-07 | Period month overflow | Subtract 88 until month <= 12 | SEN525 |
| D-08 | Period month portion = 00 | Subtract 88 once more (301122 fix) | SEN525 |
| D-09 | Run-at date or time only | ERR,4 / ERR,6 | schedule validation |
| D-10 | Run-at date invalid / before today | ERR,4 / ERR,5 | IDATE / DATCHG |
| D-11 | Run-at time out of range or earlier today | ERR,7 | schedule validation |
| D-12 | Cmd 07 Accept | CANCOD='OK', return From/To | KG |
| D-13 | Controller sees 'OK' | Submit SEN525JQ (scheduled or now) | SEN525CL |
| D-14 | CPF2817 on attachment path | Skip delivery, go to cleanup | SEN525JQ MONMSG |

---

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | SGM580 passes | Screen open |
| (menu) | SGM580 fails | Ended (no screen) |
| Screen open | Email gate fails | Screen open (ERR,8, blocked) |
| Screen open | User edits fields | Validating |
| Validating | Error raised | Screen open (field locked) |
| Validating | Cmd 01 | Cancelled ('KA') |
| Validating | Cmd 07, valid | Accepted ('OK', period derived) |
| Accepted | No run-at | Job submitted immediately |
| Accepted | Run-at present | Job scheduled |
| Job running | SEN527/529/528 done | Exporting files |
| Exporting | SMLFTPC1 done | Cleanup (WORKF999 retained) |
| Any job state | CPF2817 | Cleanup (delivery skipped) |

---

## 8. Business Rules

### 8.1 Screen Inputs and Validation Rules

| No | Rule | Source basis |
|---|---|---|
| BR-01 | A registered email address is mandatory. SGM670 checks the user's email in the employee master; if not 'Y', ERR,8 "You do not have email address in employee master." is shown and the screen blocks acceptance. | SEN525.RPG entry + loop |
| BR-02 | As At Month (WREPYM, YYYYMM) is required; blank is rejected (ERR,1 "As at month must not be blank."). | SEN525.RPG |
| BR-03 | The As At Month must form a valid date (first day, SGM525; ERR,2 "As at month must be in YYYYMM format.") and be within the supported year range (DAT506). | SEN525.RPG |
| BR-04 | The "As At Month must be <= system month" check (ERR,3) is commented out (301224, "Temporary allow future month"); future months are temporarily permitted. | SEN525.RPG |
| BR-05 | The report period is computed automatically: To = As At Month; From = As At Month minus 35 months (a 36-month, 3-year window ending at the As At Month). The month arithmetic normalizes month overflow (while month > 12, subtract 88) and applies a boundary fix when the month portion lands on 00 (301122, "Amend month from compute error"). Period From and Period To are displayed (output only) on the screen. | SEN525.RPG |
| BR-06 | Run at Date / Run at Time are optional. If either is entered, both must be entered (ERR,4 / ERR,6 pattern). The date must be valid, in a supported year, and not before the current date (ERR,4 / ERR,5). The time must be a valid HHMMSS value (ERR,7) -- minutes and seconds must be 59 or less, and if the Run at Date is today the time must not be earlier than the current time. | SEN525.RPG schedule validation |
| BR-07 | Cmd 07 (Accept) returns the computed From/To months to the controller with code 'OK'; Cmd 01 (Return) cancels with code 'KA'. | SEN525.RPG |
| BR-08 | There is no school or course selection in this module; the extract covers the full business scope (all schools). | SEN525.RPG (no multi-select, no work-file scope) |

### 8.2 Batch Processing Rules (SEN525CL / SEN525JQ)

| No | Rule | Source basis |
|---|---|---|
| BR-09 | On accept, the controller queries menu option 8228 (MENU16) for the background job queue name and submits one background job (SEN525JQ) with the From and To months (as text). If a Run at Date/Time was entered the job is scheduled (SCDDATE/SCDTIME); otherwise it is submitted immediately. A job-submitted message is displayed via MSGJOBQ. | SEN525CL |
| BR-10 | The background job allocates its own unique member (MBRGET inside the job) and creates members for the enrolment work file (WRKERP), its logical file (WRKERPL1, linked to WRKERP via ADDLFMBR) and the output file (WORKF999); all three are overridden as share. | SEN525JQ |
| BR-11 | The batch calls SEN527 (From/To), then SEN529 (From/To), then SEN528 (title) to build the enrolment data and the report. SEN527, SEN528 and SEN529 source was not found in any searched library; their internal rules are: Unable to determine from source code. | SEN525JQ |
| BR-12 | Output layout: report rows in WORKF999 (fixed record); the same member is exported twice -- as the message file (CRLF line endings, DEV568 option 36) and as the CSV attachment (PC-ASCII, LF line endings, DEV568 option 37). DEV567 prepares the CSV export; DEV584 sets up the email parameters (email/message values passed are blank -- see O-06). | SEN525JQ |
| BR-13 | Delivery via SMLFTPC1: message file and CSV attachment sent to the mail and attachment targets configured in menu options 200 and 214 (MENU55). If the attachment file path is unavailable (CPF2817) the job skips delivery and goes straight to cleanup. | SEN525JQ |
| BR-14 | Cleanup removes all overrides and the WRKERPL1 and WRKERP work-file members. The ZAPMBR for WORKF999 is commented out (271224, "Temporary stop remove work file WORKF999") -- the output member is deliberately retained after the run. | SEN525JQ END |

### 8.3 Output

- Email with a message file and a CSV attachment (both exported from
  WORKF999): the school enrolment report for the 36-month period ending at the
  As At Month. The report columns and title are produced by SEN528, whose
  source is not staged: Unable to determine from source code.

---

## 9. User Stories

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

### US-001 | Be Authorised and Have an Email Address

**As a** student administration user,
**I want to** be able to open the 3-year enrolment download only if I am
authorised for the program and have an email address on file,
**so that** the extract is delivered to me and restricted to people who may use
it.

**Acceptance criteria**
- If I am not authorised for the program, the module ends without showing the
  screen.
- If I do not have an email address in the employee master, I am told "You do
  not have email address in employee master." and I cannot accept the screen.
- Once my email address is on file, I can use the module normally.

### US-002 | Pick the As-At Month and See the Derived 3-Year Period

**As a** student administration user,
**I want to** enter a single "As At Month" and have the 3-year report period
derived for me,
**so that** I always get a consistent three-year enrolment history ending at the
month I care about.

**Acceptance criteria**
- The As At Month is required, in YYYYMM form; a blank month is rejected with
  an error message.
- A badly formed month or a month in an unsupported year range is rejected with
  an error message.
- The screen shows the computed Period From and Period To: the period is the
  36 months (3 years) ending at the As At Month.
- I cannot edit the Period From or Period To directly; they are derived from
  the As At Month.
- There is no school or course selection; the extract covers the full business
  scope (all schools).

### US-003 | Run the Extract Now or Schedule It

**As a** student administration user,
**I want to** either let the extract run straight away or schedule it for a
future date and time,
**so that** I can time the email delivery to my working day.

**Acceptance criteria**
- If I leave both Run at Date and Run at Time blank, the run is submitted
  immediately and I see a message that the batch job has been submitted.
- I can enter a future Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS); the
  job is scheduled for that time on the batch queue.
- Entering only the date, or only the time, is rejected.
- An invalid date, a date in an unsupported year, or a date before the current
  date is rejected with an error message.
- An invalid time (for example minutes or seconds above 59, or an earlier time
  on the current date) is rejected with an error message.
- Accepting the screen (Cmd 07) hands over to the submission step.

### US-004 | Receive the 3-Year Enrolment Extract by Email

**As a** student administration user,
**I want to** receive the 3-year school enrolment result as a CSV attachment by
email,
**so that** I can analyse the enrolment history in my own spreadsheet tools.

**Acceptance criteria**
- The background run builds the school enrolment data for the 36-month period
  ending at my As At Month.
- The report is produced for the full business scope (all schools).
- The result is emailed to my email address as a CSV file plus a message file
  to the configured mail target.
- If the email attachment cannot be prepared, the run finishes without
  delivering the email.
- Temporary working files for the run are removed, except the output file
  member which is currently retained after the run.

---

## 9A. Embedded ERD (Business View)

> **Module:** School Enrolment Download ( 3 Years ) (SEN525CL / SEN525 / SEN525JQ / SEN527 / SEN529 / SEN528)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| User Preference | MENUPRF | USERID | Resolve logged-in user to internal user number |
| System Control | MENUCTL | (chained on key 1) | Screen header text |
| Employee Master | SYSEMP | (via SGM670) | Source of the user's email address for the email gate |
| Enrolment Work (work) | WRKERP | (member) | Enrolment data for the period, built by SEN527/SEN529 (source not found) |
| Enrolment Work (logical) | WRKERPL1 | (member, linked to WRKERP) | Logical view over the enrolment work file |
| Report Output (work) | WORKF999 | (member) | Final report rows (written by SEN528, source not found); source of message + CSV |

### 9A.2 Entity Definitions

- **USER_PREFERENCE** (MENUPRF): One row per user profile; resolves the
  logged-in user ID to the internal user number used by the email gate.
- **EMPLOYEE_MASTER** (SYSEMP): One row per employee; SGM670 reads the user's
  email address from here. The exact field tested is Unable to determine from
  source code (SGM670 is staged; the file is referenced through it).
- **REPORT_PERIOD**: The derived 36-month window. As At Month is user input;
  Period To = As At Month; Period From = As At Month minus 35 months (with the
  month-00 boundary fix).
- **ENROLMENT_WORK** (WRKERP): The per-run enrolment data for the period, built
  by SEN527/SEN529 (source not found). Field list is Unable to determine from
  source code; the logical file WRKERPL1 is a keyed view over it.
- **REPORT_OUTPUT** (WORKF999): The final report rows written by SEN528 (source
  not found). Exported as both the message file and the CSV attachment. The
  member is retained after the run (cleanup commented out, 271224).
- **SYSTEM_CONTROL** (MENUCTL): Screen header text.

### 9A.3 Relationship Descriptions

- The logged-in user profile **has** an employee master row (EMPLOYEE_MASTER)
  that the email gate (SGM670) checks for an email address; without one the
  module blocks.
- The REPORT_PERIOD (3-year window) **drives** the enrolment build: SEN527 and
  SEN529 are called with the From/To months (their rules are Unable to
  determine from source code).
- The ENROLMENT_WORK data **feeds** the report: SEN528 writes the report rows
  into REPORT_OUTPUT (WORKF999).
- The same REPORT_OUTPUT member is exported twice: as the message file (CRLF)
  and as the CSV attachment (PC-ASCII, LF).

### 9A.4 Key Design Notes

- The module is a minimal selection front end: one As-At month plus an optional
  schedule, with the 3-year period derived automatically. There is no school or
  course scoping and no selection work files.
- Authorization is enforced at two levels: SGM580 program authorization in the
  controller, and the SGM670 email gate on the screen (a delivery prerequisite).
- All batch intermediates are multi-member work files created inside the
  background job (MBRGET within the job); the controller does not allocate
  members.
- The output member (WORKF999) is deliberately retained after the run because
  its cleanup line is commented out (271224, "Temporary stop remove work file
  WORKF999").

### 9A.5 ERD Diagram (Figure 4)

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER_PREFERENCE {
        string user_id PK
        int internal_user_number
    }
    EMPLOYEE_MASTER {
        string user_id FK
        string email_address
    }
    REPORT_PERIOD {
        int as_at_month
        int period_from
        int period_to
    }
    ENROLMENT_WORK {
        int school_number
        int course
        int month
        int enrolment_count
    }
    REPORT_OUTPUT {
        string report_title
        int school_number
        int month
        int enrolment_value
    }
    SYSTEM_CONTROL {
        int key PK
        string header_text
    }

    USER_PREFERENCE ||--o| EMPLOYEE_MASTER : "email gate (SGM670)"
    REPORT_PERIOD ||--o{ ENROLMENT_WORK : "3-year window drives build (SEN527/529 not staged)"
    ENROLMENT_WORK ||--o{ REPORT_OUTPUT : "report written (SEN528 not staged)"
    SYSTEM_CONTROL ||--o| USER_PREFERENCE : "session context"
```

---

## 10. Validation Rules

| Field | Rule | Error |
|---|---|---|
| (user) | Email address present in employee master (SGM670) | ERR,8 |
| As At Month | Required (not zero) | ERR,1 |
| As At Month | Valid date as first day (SGM525) | ERR,2 |
| As At Month | Within supported year (DAT506) | DAT506 message |
| As At Month | <= system month (commented out, 301224) | ERR,3 (unreachable) |
| Run at Date | Both or neither with time | ERR,4 / ERR,6 |
| Run at Date | Valid date (IDATE), supported year (DAT506) | ERR,4 / ERRMSG |
| Run at Date | Not before current date | ERR,5 |
| Run at Time | Range 000000-235959, min<=59, sec<=59 | ERR,7 |
| Run at Time | If today, not before current time | ERR,7 |

---

## 11. Business Objects

| Business Object | Carried By | Description |
|---|---|---|
| As At Month | WREPYM (YYYYMM) | The reference month ending the period |
| Report Period | WFRYM / WTOYM | Derived 36-month window |
| Run-at schedule | WRUNDT / WRUNTM | Optional schedule |
| Email flag | QDWNYN | SGM670 email gate result |
| Enrolment data | WRKERP / WRKERPL1 | Built by SEN527/SEN529 (not staged) |
| Report rows | WORKF999 | Written by SEN528 (not staged); msg + CSV source |

---

## 12. Database Analysis

### 12.1 Reference and Work Files

| File | Type | Access | Used By | Purpose |
|---|---|---|---|---|
| MENUCTL | Disk (ref) | CHAIN | SEN525 | Header text |
| MENUPRF | Disk (ref) | CHAIN | SEN525 | User resolution |
| SYSEMP | Disk (ref) | (via SGM670) | SGM670 | User email address |
| WRKERP | Work | (batch) | SEN525JQ, SEN527/529/528 | Enrolment data (not staged) |
| WRKERPL1 | Work (logical) | (batch) | SEN525JQ, SEN527/529/528 | Logical view over WRKERP |
| WORKF999 | Work (O) | (batch) | SEN525JQ, SEN528 | Report rows (msg + CSV source) |

Note: the enrolment reference files actually read by SEN527/SEN529/SEN528 are
Unable to determine from source code (programs not staged).

---

## 13. Data Flow

```
User input (As At Month, run-at)
   |
   v
SEN525 --validate + derive--> WFRYM (From) + WTOYM (To) + run-at
   |
   v
SEN525CL --submit--> SEN525JQ (From/To text)
   |
   v
SEN527 + SEN529 --> WRKERP / WRKERPL1 (enrolment data)
   |
   v
SEN528 --> WORKF999 (report rows)
   |
   v
CPYTOIMPF --> IFS (message file + CSV, both from WORKF999) --> SMLFTPC1 --> email
```

---

## 14. User Interface Analysis

### 14.1 Screen 1 -- Selection (SCRN1)

| Position | Field | I/O | Description |
|---|---|---|---|
| 1,20 | CTLCTR | O | Screen control |
| 1,71 | SCDATE | O | System date (DD/MM/YYYY) |
| 2,20 | TITLE | O | "School Enrolment Download ( 3 Years )" (TTL,1) |
| 2,71 | TIME | O | Current time |
| 7,25 | WREPYM | B | As At Month (YYYYMM) |
| 9,25 | WFRYM | O | Period From (derived) |
| 9,37 | WTOYM | O | Period To (derived) |
| 15,25 | WWRUND | B | Run at Date (DD/MM/YYYY) |
| 17,25 | WRUNTM | B | Run at Time (HH:MM:SS) |
| 21,10 | ERROR | O | Error message line |
| 22,2 | CTLSCR | O | Screen control |

Command keys: 01 Return (cancel), 07 Accept Selections.

---

## 15. Reports

- Single CSV report for the 36-month period ending at the As At Month, all
  schools. The report title and columns are produced by SEN528 (source not
  staged): Unable to determine from source code. Delivered by email with a
  message file (same source file, WORKF999). No on-screen or spooled report is
  produced by the staged programs.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Purpose |
|---|---|---|
| SEN525CL | RTVUSRPRF | Retrieve user profile |
| SEN525CL | SGM580 | Program authorization (SCH/'SEN525', level 1) |
| SEN525CL | SEN525 | Selection screen |
| SEN525CL | MENU16 | Job queue lookup (8228) |
| SEN525CL | MSGJOBQ | Submission message |
| SEN525 | MENUPRF / MENUCTL | User resolution, header |
| SEN525 | SGM670 | Email address gate |
| SEN525 | SGM525 | Month validity |
| SEN525 | DAT505 / IDATE / DAT506 / DATCHG / DAT507 / DAT508 / DATGET | Date handling |
| SEN525JQ | MBRGET / ADDMBR / ADDLFMBR / OVRDBF | Work-file setup |
| SEN525JQ | SEN527 / SEN529 | Enrolment build (not staged) |
| SEN525JQ | SEN528 | Report writer (not staged) |
| SEN525JQ | DEV567 / DEV584 / DEV568 | Export + email setup |
| SEN525JQ | CPYTOIMPF | IFS export |
| SEN525JQ | MENU55 | Mail/attachment targets (200/214) |
| SEN525JQ | SMLFTPC1 | FTP delivery |
| SEN525JQ | ZAPMBR | Cleanup |

### 16.2 Display Files

| Display File | Record | Used By |
|---|---|---|
| SEN525FM | SCRN1 | SEN525 |

---

## 17. Error Handling

- Controller: SGM580 failure ends the program before the screen.
- Screen: field-level validation with specific ERR messages and field locking
  (DSPATR RI/PC); the error line (21,10) displays the message; the email gate
  blocks acceptance.
- Job: CPF2817 (attachment path unavailable) is monitored and skips delivery;
  cleanup (DLTOVR + ZAPMBR) runs on all exit paths; WORKF999 member retained
  (271224).

---

## 18. Security

- SGM580 program authorization (category 'SCH', program 'SEN525', minimum
  level 1) is enforced in the controller before the screen is shown.
- The email gate (SGM670) is a delivery prerequisite enforced on the screen;
  users without an email address cannot accept the run.
- MENUPRF resolves the user for the email gate.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    CL[SEN525CL] --> AUTH[SGM580]
    CL --> S525[SEN525]
    CL --> M16[MENU16]
    CL --> MSG[MSGJOBQ]
    S525 --> S670[SGM670]
    S525 --> D525[SGM525]
    S525 --> DATES[DAT505/IDATE/DAT506/DATCHG/DAT507/DAT508/DATGET]
    CL --> JQ[SEN525JQ]
    JQ --> A527[SEN527 not staged]
    JQ --> A529[SEN529 not staged]
    JQ --> A528[SEN528 not staged]
    JQ --> D567[DEV567/DEV584/DEV568]
    JQ --> M55[MENU55]
    JQ --> FTP[SMLFTPC1]
    JQ --> ZAP[ZAPMBR]
```

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    U[User] --> CL[SEN525CL auth SGM580]
    CL --> SCR[SEN525 Screen]
    SCR --> PERIOD[3-year period From/To]
    PERIOD --> CTRL[Submit job]
    CTRL --> JOBQ[Job Queue 8228]
    JOBQ --> BG[SEN525JQ]
    BG --> BUILD[SEN527 + SEN529 build]
    BUILD --> LIST[WRKERP/WRKERPL1]
    BG --> RPT[SEN528 report]
    RPT --> OUT[WORKF999]
    OUT --> MAIL[SMLFTPC1 email]
```

---

## 21. Logical Architecture

- Authorization layer: SGM580 in the controller (program access) + SGM670 on
  the screen (email delivery prerequisite).
- Interactive layer: SEN525 (As-At month, derived 3-year period, schedule)
  driven by SEN525CL.
- Scheduling layer: MENU16 job-queue lookup (option 8228); SBMJOB immediate or
  scheduled.
- Batch layer: SEN525JQ allocates its own members and orchestrates build
  (SEN527/SEN529), report (SEN528), export (DEV567/568/584, CPYTOIMPF) and
  delivery (SMLFTPC1).
- Data layer: reference files (MENUCTL, MENUPRF, SYSEMP via SGM670) and
  multi-member work files (WRKERP, WRKERPL1, WORKF999).

---

## 22. Diagram Index

| Figure | Name | Location |
|---|---|---|
| Fig 1 | Process Flow | Section 5.2 |
| Fig 2 | Component Graph | Section 20 |
| Fig 3 | Call Hierarchy | Section 19 |
| Fig 4 | ERD | Section 9A.5 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- SEN525 is low-to-medium complexity: a single screen loop with month
  validation, a derived-period computation and schedule validation. No
  multi-select subroutines.
- SEN525JQ is low complexity: member setup, three sequential program calls,
  dual export and delivery, matching the sibling download drivers.

### 23.2 Notable Patterns

- Two-level access control: SGM580 program authorization + SGM670 email gate.
- Automatic period derivation (36-month window) instead of user-entered
  From/To; the From-month computation includes a documented boundary fix
  (301122).
- Member allocation inside the background job (MBRGET within SEN525JQ) rather
  than the controller.
- Single output member (WORKF999) reused as both message file and CSV
  attachment.

### 23.3 Missing Documentation

- SEN527/SEN529 (enrolment build) and SEN528 (report writer) source is not
  available; their rules, reference files and report layout are undocumented
  here (Unable to determine from source code).
- DEV567/DEV568/DEV584 and SMLFTPC1 are shared utilities not staged; internals
  out of scope.

### 23.4 Commented-out / removed code

- SEN525: the future-month gate (WREPYM > WSYSYM -> ERR,3) is commented out
  with a 30124 marker (change 301224 "Temporary allow future month"); ERR,3 is
  unreachable.
- SEN525JQ: the ZAPMBR('WORKF999') cleanup line is commented out (271224
  "Temporary stop remove work file WORKF999"); the output member is retained.
- SEN525CL: the scheduled-path MSGJOBQ call has no PARM (the immediate path
  passes 'SEN525JQ  '); the submission confirmation may not display for
  scheduled runs.
- SEN525JQ: &TITLE, &EMAIL, &MSGTX1 and &MSGTX2 are never assigned; blank
  values are passed to SEN528 and DEV584.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role |
|---|---|
| MENUCTL | System control |
| MENUPRF | User preference |
| SYSEMP | Employee master (via SGM670 email gate) |
| WRKERP | Enrolment work file (work) |
| WRKERPL1 | Logical file over WRKERP (work) |
| WORKF999 | Report output (work) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SEN525CL / SEN525 / SEN525FM | Screen and wrapper | Available |
| SEN525JQ | Background job driver | Available |
| SEN527 / SEN529 | Enrolment data build (batch) | Not found |
| SEN528 | Report writer (WORKF999) | Not found |
| SGM580 | Program authorization (SCH category) | Available |
| SGM670 | User email address check (employee master) | Available |
| SGM525, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, IDATE | Date handling | Available |
| MENU16, MENU55, MSGJOBQ | Menu/option lookups, job message | Available |
| MBRGET, ADDMBR, ADDLFMBR, ZAPMBR | Work-file member management | Available |
| DEV567, DEV568, DEV584 | Output path / email setup | Not found |
| SMLFTPC1 | FTP file transfer to email server | Not found |

### A.3 Display Files

| Display File | Used By |
|---|---|
| SEN525FM | SEN525 |

### A.4 Printer Files

None.

### A.5 Summary

- 4 staged source files (SEN525CL, SEN525, SEN525FM, SEN525JQ).
- 3 referenced batch programs not found (SEN527, SEN529, SEN528).
- SGM580 authorization and SGM670 email gate are both active (unlike the
  sibling S532-S534 modules, which have no in-module SGM580 call).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Path |
|---|---|
| SEN525CL.CLP | 01_SOURCE_FILE/SEN525_School_Enrolment_Download_3Yrs/SEN525CL.CLP |
| SEN525.RPG | 01_SOURCE_FILE/SEN525_School_Enrolment_Download_3Yrs/SEN525.RPG |
| SEN525FM.DSPF | 01_SOURCE_FILE/SEN525_School_Enrolment_Download_3Yrs/SEN525FM.DSPF |
| SEN525JQ.CLP | 01_SOURCE_FILE/SEN525_School_Enrolment_Download_3Yrs/SEN525JQ.CLP |

(No source text is reproduced; the staged files above are authoritative.)

---

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View standard; Markdown only; full embedded BR/US/ERD |

---

## Appendix D: Program Call Matrix

### SEN525CL.CLP

| Calls | Called With |
|---|---|
| RTVUSRPRF | user profile |
| SGM580 | 'SCH', user, level 1, 'SEN525' |
| SEN525 | From/To (numeric), run-at, cancel code |
| MENU16 | option 8228 -> job queue |
| SBMJOB | CALL SEN525JQ (scheduled or now) |
| MSGJOBQ | 'SEN525JQ' (immediate path only) |

### SEN525.RPG

| Calls | Called With |
|---|---|
| SGM670 | email flag (QDWNYN) |
| SGM525 | As At Month validity |
| DAT505 | run-at century |
| IDATE | run-at date validity |
| DAT506 | month / run-at year range |
| DATCHG | format conversion |
| DAT507 | DMY/YMD conversion |
| DAT508 / DATGET | system date |

### SEN525JQ.CLP

| Calls | Called With |
|---|---|
| MBRGET / ADDMBR / ADDLFMBR | WRKERP, WRKERPL1, WORKF999 members |
| OVRDBF | WRKERP, WRKERPL1, WORKF999 |
| SEN527 | From/To (build) |
| SEN529 | From/To (build) |
| SEN528 | title (blank) |
| DEV567 | CSV export setup |
| DEV584 | email setup (blank params) |
| DEV568 | message name (36) / CSV name (37) |
| CPYTOIMPF | message + CSV from WORKF999 |
| MENU55 | options 200 / 214 |
| SMLFTPC1 | message + attachment delivery |
| ZAPMBR | cleanup (WORKF999 line commented out) |
