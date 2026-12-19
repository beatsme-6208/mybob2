# SPM202 -- CI Download By Sch/Base/Course
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S520.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12 |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

CI Download By Sch/Base/Course (module S520) lets a finance user with an email address
enter a Date From/To range (DD/MM/YYYY) and an optional run-at date/time, and submit (or
schedule) a batch job that extracts course income for that range and delivers it as a
per-school, per-base, per-course CSV file (with a message file) to configured mail server
locations via FTP. The interactive program (SPM202) is a single date-range selection
screen behind the controller (SPM202CL). The batch driver (SPM203JQ) creates per-job
workfile members, opens SCHAUD with an OPNQRYF month-year window, builds the workfile via
SPM857 (shared with SPM854; not staged), and has SPM203 write the CSV rows to the
WORKFILE member. It composes the streamfiles and uploads them with SMLFTPC1.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM202CL.CLP | 63 | Controller: call SPM202, submit SPM203JQ |
| 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM202.RPG | 323 | Selection screen + validation |
| 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM202FM.DSPF | 77 | Screen SPM202FM (record SCRN1) |
| 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM203JQ.CLP | 164 | Batch driver: OPNQRYF SCHAUD, build, CSV, compose, FTP |
| 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM203.RPG | 252 | Write CSV rows (per school/base/course) to WORKFILE |

### 1.2 Scope

In scope: selection screen, email gate, date-range and run-at validation, job submission,
the batch CSV writer (SPM203) and delivery driver. Out of scope: SPM857 (workfile
builder, shared with SPM854) -- not staged -- and delivery program internals (DEV567/
DEV584/DEV568 CTLSRC available; SMLFTPC1 not staged).

## 2. Program Overview

### 2.1 SPM202CL.CLP (controller)

Declares cancel code, From/To dates (8 numeric + char each), run-at date/time (numeric
and char), and job-queue variables. It CALLs SPM202 with (FRDT, TODT, XRUNDT, XRUNTM,
CANCOD). If CANCOD = 'KA' it ends. Otherwise it reads option 8228 from MENU16 for the job
queue, converts both dates to char, and -- if the run-at date is non-zero -- submits job
SPM203JQ (CALL SPM203JQ PARM(FRDTC TODTC)) with SCDDATE/SCDTIME (scheduled); otherwise it
submits immediately (label SCREEN1). It then CALLs MSGJOBQ with job name 'SPM203JQ '. An
interactive branch (GOTO INTERACT) is commented out.

### 2.2 SPM202.RPG (selection program, OPM)

*ENTRY PLIST receives From/To dates (8 numeric each), run-at date/time and cancel code.
Opens SPM202FM (workstation), MENUCTL, MENUPRF (K). Chains MENUCTL, chains MENUPRF on the
user ID (indicator 97) and stores the user's numeric identity (INUSR#). Initialises
QDWNYN to blanks and CALLs SGM670 (email check); if the user has no email address error
10 is shown. INIT gets the system date (DATGET), converts it to YYYYMMDD (DAT507) and
derives the system month (WSYSYM). Main loop at tag START: EXFMT SCRN1, clear error, Cmd
01 (KA) returns with cancel 'KA'; the QDWNYN IFNE 'Y' check re-shows error 10; validate
Date From (blank, format, year range), validate Date To (blank, format, year range), From
<= To, then the 24-month span check (fully commented out), validate run-at date/time, Cmd
07 (KG) sets cancel 'OK'. Error record ERR (11 messages; 11 never raised).

### 2.3 SPM202FM.dspf (screen)

Record SCRN1, 24x80, function keys CF01/CF07, KEEP, BLINK, MSGLOC(24), PRINT. Title
"SPM202" and "Course Income Download By Sch/Course" (TTL from the RPG). Fields: Date From
(WFRDT, 8 numeric DD/MM/YYYY, EDTWRD, indicator 23), To (WTODT, 8 numeric, indicator 24),
system date (SCDATE 8 numeric display), Run at Date (WWRUND 8 numeric, indicator 31), Run
at Time (WRUNTM 6 numeric, indicator 32). Error line (60-char red, indicator 21). Help
lines "Cmd 01 = Return", "Cmd 07 = Accept Selections". The record TEXT is stale ("Event
performance reporting selection screen").

### 2.4 SPM203JQ.CLP (batch driver)

PGM PARM(&FRDTC &TODTC) -- From/To dates as 8 char (DDMMYYYY). Declares streamfile,
target, email and title variables. It generates a unique member (MBRGET) and
adds/overrides per-job members of SGPOST1, WORKFILE, WRKDLC (shared) and WRKSCH (shared).
It reduces each 8-digit DDMMYYYY date to a 6-digit month-year value (the day is dropped)
and opens SCHAUD via OPNQRYF with the selection "centre indicator = 1 AND transaction
date >= From month-year AND transaction date <= To month-year", clears the WRKSCH member,
CALLs SPM857 (builds WRKSCH; not staged, shared with SPM854), releases SCHAUD, re-keys
WRKSCH on (location, base, reference, item) and CALLs SPM203 with (FRDT, TODT, TITLE). It
then builds the CSV attachment name (DEV567: title, CSV, member), composes the email
(DEV584), builds the message streamfile name (DEV568 option 36, MSG) and copies SGPOST1 to
it (CRLF, fixed), builds the attachment streamfile name (DEV568 option 37, CSV) and copies
WORKFILE to it (LF, PC ASCII). MONMSG CPF2817 aborts before mail send. It reads option
0200 (MENU55) for the message target and 0214 for the attachment target, and CALLs
SMLFTPC1 (MSGFIL, MSGTAR, ATTTYP 'CSV', ATTFIL, ATTTAR). At the end it releases all
overrides (DLTOVR *ALL) and deletes the four members (ZAPMBR). Note: &TITLE is declared
but never assigned in the CLP; the effective title is set by SPM203 GETTTL via pass-by
reference (see section 23.4).

### 2.5 SPM203.RPG (CSV writer, OPM)

*ENTRY PLIST receives From/To dates (8 numeric each) and the title (pass-by reference).
Opens WRKSCH (IF, re-keyed), TBLSTR (K), SGMBSE (K), SGMCCT (K), SGMCCU (K) and writes
WORKFILE (O, fixed 512). E-spec: MSG ('YMS Course Income From' / 'To'). A key list KBSE
chains SGMBSE on (base, 0, 0, 0). Subroutine GETTTL builds the title from the MSG text
and the From/To dates. Main loop: read WRKSCH in order; flag misc-transaction types
(04/24/44, indicator 31); chain TBLSTR on the location for the school name (blank on
miss); chain SGMBSE (base level) for the base description; if a course transaction, chain
SGMCCU on the item for the course number and SGMCCT for the course name (8) and
description (40) (blank/zero on miss); if a misc transaction, set course name "MISC" with
blank description. The row group is (school, base, course name): on the first record the
two header rows (ADDRC0 title row, ADDRC1 column row) are written; when the group
changes (or at end of file) the accumulated row (ADDRC2) is written with the course total
(amount x quantity summed within the group), and accumulation resets.

## 3. Functional Specification

### 3.1 Email gate

- QDWNYN initialised to blanks; CALL SGM670; if 'N' error 10 is shown before the screen
  and re-shown on every Enter. Active in this module.

### 3.2 Date-range selection

- WFRDT/WTODT (8 numeric DDMMYYYY). From blank -> 01; format -> 02 (SGM525); year range
  via DAT506. To blank -> 03; format -> 04 (SGM525); year range via DAT506. From > To ->
  05. The 24-month span check (error 11) is commented out; no "To <= current date" check
  exists.

### 3.3 Run-at date/time selection

- Both zero -> skip (immediate). Date blank with time set -> 06; invalid date -> 06; year
  range via DAT506; date before current -> 07. Time zero with date -> 08; out of range or
  bad minute/second -> 09; same-day past time -> 09.

### 3.4 Accept and job submission

- Cmd 07 sets cancel 'OK'. The CLP resolves the job queue (option 8228, MENU16), submits
  SPM203JQ (scheduled if a run-at date is set), and notifies via MSGJOBQ 'SPM203JQ '.

### 3.5 Batch CSV build and delivery (SPM203JQ / SPM203)

- Per-job members of SGPOST1/WORKFILE/WRKDLC/WRKSCH created and overridden.
- SCHAUD OPNQRYF with the From-To month-year window (day dropped) and centre = 1; WRKSCH
  cleared; SPM857 builds WRKSCH (not staged); WRKSCH re-keyed on (location, base,
  reference, item).
- SPM203: build title (GETTTL); read WRKSCH in order; per record resolve school name
  (TBLSTR), base description (SGMBSE base level), course name/description (SGMCCU +
  SGMCCT, or "MISC" for misc types); accumulate the amount (amount x quantity) per
  (school, base, course name) group; write header rows once and one detail row per group.
- DEV567/DEV584/DEV568 compose the names; CPYTOIMPF copies SGPOST1 (message, CRLF) and
  WORKFILE (CSV, LF, PC ASCII).
- MENU55 options 0200/0214 supply the targets; SMLFTPC1 uploads both; CPF2817 aborts
  before mail send; DLTOVR *ALL and ZAPMBR clean up.

## 4. Logical Application Structure

- Controller CLP -> selection RPG (one screen, INIT subroutine) -> on accept submit batch
  job.
- Batch: CL driver (SPM203JQ) -> OPNQRYF SCHAUD -> shared builder (SPM857, not staged) ->
  CSV writer (SPM203) -> streamfile compose (DEV567/DEV584/DEV568 + CPYTOIMPF) ->
  delivery (MENU55 + SMLFTPC1).
- No spooling from the interactive program; outputs are the delivered files and the
  job-queue notification.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP shows the selection screen. The user enters the Date From/To and an optional
run-at date/time. If the user has no email address, error 10 blocks submission. On Enter
the program validates the dates and run-at date/time; on Cmd 07 it returns 'OK'. The CLP
resolves the job queue and submits SPM203JQ (scheduled or immediate), then notifies. The
job creates its workfile members, opens SCHAUD for the month-year window, builds WRKSCH
via SPM857, writes the CSV via SPM203, composes the message and CSV streamfiles, uploads
them via SMLFTPC1 to the MENU55 targets, and releases overrides and deletes the members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM202CL] --> B[Call SPM202 selection screen]
    B --> C{Command key}
    C -- Cmd01 Return --> Z[End]
    C -- Enter --> D{User has email address}
    D -- no --> E[Show error 10, re-prompt]
    E --> B
    D -- yes --> F[Validate Date From/To and run-at date/time]
    F -- error --> G[Show error, re-highlight fields]
    G --> B
    F -- ok --> H{Cmd07 Accept}
    H -- no --> B
    H -- yes --> I[Resolve job queue option 8228]
    I --> J{Run-at date set}
    J -- yes --> K[Submit SPM203JQ scheduled]
    J -- no --> L[Submit SPM203JQ immediately]
    K --> M[MSGJOBQ notify SPM203JQ]
    L --> M
    M --> Z
    K --> N[Batch: create per-job members SGPOST1, WORKFILE, WRKDLC, WRKSCH]
    L --> N
    N --> O[OPNQRYF SCHAUD From-To window, centre = 1]
    O --> P[SPM857 build WRKSCH]
    P --> Q[Re-key WRKSCH, SPM203 write CSV rows to WORKFILE]
    Q --> R[Build message and CSV streamfiles]
    R --> S[Read targets MENU55 0200 and 0214]
    S --> T[SMLFTPC1 upload message and attachment]
    T --> U[Release overrides, delete workfile members]
    U --> Z
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| Cancel vs accept | CANCOD = 'KA' vs 'OK' | CLP ends vs submits job |
| Email gate | QDWNYN = 'Y' | 'N': error 10, block submission |
| Date From blank | WFRDT = 0 | error 01 |
| Date From format | SGM525 | error 02 |
| Date From year range | DAT506 | DAT506 message |
| Date To blank | WTODT = 0 | error 03 |
| Date To format | SGM525 | error 04 |
| Date To year range | DAT506 | DAT506 message |
| From after To | WFRDT > WTODT | error 05 |
| Span > 24 months | commented out | error 11 never raised |
| Run-at skip | date = 0 and time = 0 | skip validations |
| Run-at date blank | WWRUND = 0 (time set) | error 06 |
| Run-at date valid | IDATE / DAT506 | error 06 / DAT506 message |
| Run-at date past | century/date < current | error 07 |
| Run-at time zero | WRUNTM = 0 (date set) | error 08 |
| Run-at time range | 0..235959, min/sec <= 59 | error 09 |
| Run-at time past today | date = today and time < now | error 09 |
| Job scheduling | run-at date non-zero | scheduled vs immediate |
| Misc vs course row | STXTYP 04/24/44 | course name "MISC" vs SGMCCU/SGMCCT lookup |
| Row group change | school or base or course name differs | write accumulated row, reset |
| Mail delivery | CPF2817 caught | abort before SMLFTPC1 |

## 7. State Transitions

No record state transitions. The only state is the per-run workfile lifecycle: members
created (ADDMBR) -> WRKSCH cleared/rebuilt, WORKFILE written -> overrides released
(DLTOVR *ALL) and members deleted (ZAPMBR).

## 8. Business Rules

### BR-001: The controller performs no explicit authority check
SPM202CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM202CL.CLP full text.

### BR-002: The user must have an email address (gate active)
SGM670 is called at start; without an email address error 10 is shown before the screen
and on every Enter, blocking submission. (Active here and in SPM165; commented out in
SPM854.)
Source: SPM202.RPG lines 41-47, 61-64; ERR line 10.

### BR-003: The Date From is mandatory and must be a valid DD/MM/YYYY
Blank/zero raises error 01; format (SGM525) error 02; year range via DAT506 (its own
message).
Source: SPM202.RPG lines 66-100.

### BR-004: The Date To is mandatory and must be a valid DD/MM/YYYY
Blank/zero raises error 03; format (SGM525) error 04; year range via DAT506 (its own
message).
Source: SPM202.RPG lines 102-136.

### BR-005: The Date From cannot be after the Date To
WFRDT > WTODT raises error 05.
Source: SPM202.RPG lines 137-142.

### BR-006: The 24-month range limit is commented out
The span check (error 11, with the 88 normalisation) is fully commented out; error 11 is
defined but never raised. No span limit and no "To <= current date" check is enforced.
Source: SPM202.RPG lines 143-152; ERR line 11.

### BR-007: Run-at date/time rules
Both zero skips validation; blank date with time set raises error 06; invalid date
error 06; year range via DAT506; date before current date error 07; zero time with date
error 08; out-of-range time or bad minute/second error 09; same-day past time error 09.
Source: SPM202.RPG lines 154-263.

### BR-008: The job is submitted to a configurable job queue, optionally scheduled
Option 8228 (MENU16) resolves the queue; SCDDATE/SCDTIME when a run-at date is set;
MSGJOBQ notifies 'SPM203JQ '.
Source: SPM202CL.CLP lines 38-60.

### BR-009: The batch job creates its own per-job workfile members
MBRGET/ADDMBR/OVRDBF for SGPOST1, WORKFILE, WRKDLC (shared) and WRKSCH (shared); DLTOVR
*ALL and ZAPMBR at the end. The WRKDLC member is created but not opened by the staged
writer; its role is "Unable to determine from source code.".
Source: SPM203JQ.CLP lines 55-63, 159-164; SPM203.RPG F-specs.

### BR-010: The From/To date range is applied to the school audit read
The 8-digit DDMMYYYY dates are reduced to 6-digit month-year values (day dropped);
SCHAUD OPNQRYF with "centre = 1 AND transaction date within window"; WRKSCH member
cleared.
Source: SPM203JQ.CLP lines 65-86.

### BR-011: The workfile is built by a shared companion program
SPM857 (not staged; shared with SPM854) builds WRKSCH; WRKSCH re-keyed on (location,
base, reference, item). Build rules "Unable to determine from source code.".
Source: SPM203JQ.CLP lines 87-93.

### BR-012: The CSV carries one row per school/base/course combination
WRKSCH is read in order; the amount (amount x quantity) is accumulated per (school, base,
course name) group; a row is written when the group changes and for the final group at
end of file. School name from TBLSTR (blank on miss); base description from SGMBSE at
base level.
Source: SPM203.RPG lines 51-128.

### BR-013: Course transactions show the course; misc transactions show MISC
For types 04/24/44 the course name is "MISC" with blank description; otherwise the item
is chained to SGMCCU (course number) and SGMCCT (course name 8, description 40), with
blank/zero on lookup miss.
Source: SPM203.RPG lines 51-57, 66-80.

### BR-014: The CSV rows are fixed 512-byte, comma-separated, quoted
WORKFILE is fixed 512. Header row 1 (ADDRC0): "YMS Course Income", "From", From date,
"To", To date. Header row 2 (ADDRC1): "School", "School Name", "Base", "Base
Description", "Course", "Course Description", "Course Total". Detail rows (ADDRC2):
school number, school name, base number, base description, course name, course
description, course total -- each field double-quoted, comma-separated.
Source: SPM203.RPG F-spec WORKFILE O 512; O-specs lines 166-248.

### BR-015: The download files are composed as streamfiles
DEV567 builds the CSV attachment name; DEV584 composes the email; DEV568 builds the
message name (option 36, MSG) and attachment name (option 37, CSV); CPYTOIMPF copies
SGPOST1 (CRLF, fixed) and WORKFILE (LF, PC ASCII).
Source: SPM203JQ.CLP lines 99-128.

### BR-016: Delivery targets come from menu options and the upload is via FTP
MENU55 option 0200 = message target, 0214 = attachment target; SMLFTPC1 uploads both;
CPF2817 aborts before mail send.
Source: SPM203JQ.CLP lines 130-157.

### BR-017: The batch job cleans up its workfile members
DLTOVR *ALL then ZAPMBR on SGPOST1, WORKFILE, WRKDLC and WRKSCH.
Source: SPM203JQ.CLP lines 159-164.

## 9. User Stories

### US-001 | Choose the date range for the download

**As a** finance user
**I want to** enter the From and To dates for the course income download
**So that** the download covers exactly the period I need

Acceptance Criteria:
- Date From and To are entered as 8 numeric digits (DD/MM/YYYY).
- A blank From date shows error 01; a malformed From date shows error 02.
- A blank To date shows error 03; a malformed To date shows error 04.
- A From date after the To date shows error 05.
- The 24-month span limit is commented out and not enforced (error 11 never raised); no
  "To <= current date" check is applied.
- The batch job extracts transactions in the month-year window from the From date to the
  To date from the school audit log (centre indicator = 1).

Source: SPM202.RPG lines 66-152; SPM203JQ.CLP lines 65-86.

### US-002 | Schedule or run the download immediately

**As a** finance user
**I want to** optionally schedule the download for a later date/time
**So that** the run happens when I want without me being at the terminal

Acceptance Criteria:
- Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) are optional; both zero = immediate.
- A blank date with a time set shows error 06; an invalid date shows error 06; a past
  date shows error 07.
- An invalid time shows error 09; a zero time with a date set shows error 08; a past time
  on a same-day date shows error 09.
- With a run-at date the job is scheduled (SCDDATE/SCDTIME); job name SPM203JQ; queue
  from option 8228; MSGJOBQ notifies.

Source: SPM202.RPG lines 154-263; SPM202CL.CLP lines 38-60.

### US-003 | Receive the per-school, per-base, per-course course income as a CSV file

**As a** finance user
**I want to** the range's course income downloaded as a CSV file summarised by school,
base and course
**So that** I can analyse course income per course in a spreadsheet

Acceptance Criteria:
- The CSV has two header rows: a title row ("YMS Course Income", From date, To date) and
  a column row ("School", "School Name", "Base", "Base Description", "Course", "Course
  Description", "Course Total").
- Each school/base/course combination has one row with the accumulated course total
  (transaction amount x quantity summed over the range).
- Course transactions show the course name and description (from SGMCCU + SGMCCT);
  misc-income transactions (types 04/24/44) show the course name "MISC" with a blank
  description.
- School name comes from the school list (blank if not found); base description from the
  course base file at base level.
- Which schools/bases/courses are included is set by SPM857 ("Unable to determine from
  source code.").
- The attachment is delivered as CSV (LF, PC ASCII) with a message file (CRLF).

Source: SPM203.RPG lines 51-128, O-specs lines 166-248; SPM203JQ.CLP lines 99-128.

### US-004 | Be required to have an email address

**As a** system administrator
**I want** only users with an email address to be able to submit the download
**So that** the delivered files can be tied to a named recipient

Acceptance Criteria:
- At start, the user's email address is checked (SGM670).
- A user without an email address sees error 10 and cannot proceed to accept.

Source: SPM202.RPG lines 41-47, 61-64.

## 9A. Embedded ERD (Business View)

> **Module:** CI Download By Sch/Base/Course (SPM202CL / SPM202) -- S520
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, WRKSCH, WORKFILE, SGPOST1, TBLSTR, SGMBSE, SGMCCU, SGMCCT, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Audit Log | SCHAUD | location + item + txn date | Source of course-income transactions |
| School Course Income Workfile | WRKSCH | location+base+reference+item | Per-job member cleared and rebuilt by SPM857 (not staged) |
| School List | TBLSTR | school # | School name for the CSV rows |
| Course Base | SGMBSE | base hierarchy | Base description for the CSV rows (base level) |
| Course Unit | SGMCCU | item # | Item to course number for course transactions |
| Course Category | SGMCCT | course # | Course name and description for the CSV rows |
| CSV Output File | WORKFILE | (row, fixed 512) | Per-job member written by SPM203; CSV attachment source |
| Message Post File | SGPOST1 | (post row) | Per-job member source of the message file |
| User Preference | MENUPRF | user | Chained at start; email gate context |
| Menu Control | MENUCTL | -- | Read at start |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o{ SCHOOL_INCOME_WORKFILE : "summarized into"
    SCHOOL_INCOME_WORKFILE }o--|| SCHOOL : "row per school"
    SCHOOL_LIST ||--|| SCHOOL : "name"
    SCHOOL_INCOME_WORKFILE }o--|| COURSE_BASE : "base description"
    SCHOOL_INCOME_WORKFILE }o--|| COURSE_UNIT : "for item"
    COURSE_UNIT }o--|| COURSE_CATEGORY : "course number"
    COURSE_CATEGORY ||--o| CSV_OUTPUT_FILE : "course name and description"
    SCHOOL_INCOME_WORKFILE ||--o{ CSV_OUTPUT_FILE : "rows written by SPM203"
    CSV_OUTPUT_FILE ||--|| DOWNLOAD_ATTACHMENT : "copied to streamfile"
    MESSAGE_POST_FILE ||--|| DOWNLOAD_MESSAGE : "copied to streamfile"
    USER_PREFERENCE ||--o| CSV_OUTPUT_FILE : "email gate for run"
    SCHOOL {
        string SchoolNumber
        string SchoolName
    }
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
        string Amount
        string Quantity
    }
    SCHOOL_INCOME_WORKFILE {
        string Location
        string Base
        string Reference
        string Item
        string TransactionType
    }
    COURSE_BASE {
        string BaseNumber
        string BaseDescription
    }
    COURSE_UNIT {
        string ItemNumber
        string CourseNumber
    }
    COURSE_CATEGORY {
        string CourseNumber
        string CourseName
        string CourseDescription
    }
    CSV_OUTPUT_FILE {
        string HeaderRow1
        string HeaderRow2
        string DetailRow
    }
    MESSAGE_POST_FILE {
        string MessageRow
    }
    DOWNLOAD_ATTACHMENT {
        string StreamfileName
        string TargetOption
    }
    DOWNLOAD_MESSAGE {
        string StreamfileName
        string TargetOption
    }
    USER_PREFERENCE {
        string User
        string NumericIdentity
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Audit Log (SCHAUD)

| Field | Type | Business meaning |
|---|---|---|
| STRLOC | numeric | School/location of the transaction |
| STITEM | numeric | Course item |
| STXTYP | numeric | Transaction type (misc-income 04/24/44 shown as MISC) |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date (month-year window applied in the query) |
| STRRET / STRQTY | numeric | Amount and quantity (multiplied and summed per course row) |

#### 9A.3.2 School Course Income Workfile (WRKSCH)

Per-job member (cleared and rebuilt by SPM857, not staged); re-keyed on (location, base,
reference, item). Build rules "Unable to determine from source code.".

#### 9A.3.3 Course Base (SGMBSE)

| Field | Type | Business meaning |
|---|---|---|
| SGBNUM | numeric | Base number (chained with sub-base/category/sub-category = 0) |
| SGBBSD | char | Base description (40 chars) shown in the CSV |

#### 9A.3.4 Course Unit (SGMCCU) / Course Category (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM (SGMCCU) | numeric | Course number resolved from the item |
| SGCSNM (SGMCCT) | char | Course name (8 chars) |
| SGCDSC (SGMCCT) | char | Course description (40 chars) |

#### 9A.3.5 CSV Output File (WORKFILE)

Fixed 512-byte per-job output member; two header rows and one row per
school/base/course group, comma-separated, double-quoted.

#### 9A.3.6 Message Post File (SGPOST1)

Per-job member source of the message file (CRLF, fixed format).

### 9A.4 Relationship Descriptions

- **School Audit Log** records in the From-To month-year window (centre = 1) are
  summarized into the per-job **School Course Income Workfile** by SPM857 (not staged).
- Each workfile record is recorded at a **School** (name from the **School List**) and
  carries a **Course Base** (base-level description).
- For course transactions the item is a **Course Unit** resolving to a **Course
  Category** (course name and description); for misc-income transactions the course is
  shown as "MISC".
- SPM203 writes one row per school/base/course group into the **CSV Output File**,
  accumulating the course total.
- **CSV Output File** and **Message Post File** are copied to streamfiles and delivered by
  SMLFTPC1 to the MENU55 0214/0200 targets.

### 9A.5 Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job; the 8-digit DDMMYYYY input
  dates are reduced to 6-digit month-year values for the selection condition.
- WRKSCH / WORKFILE / SGPOST1 (and a WRKDLC member not used by the writer) are per-job
  members created (ADDMBR) and deleted (ZAPMBR) around the run; DLTOVR *ALL releases
  overrides at the end.
- The CSV row width is fixed at 512 bytes with a single detail row template (ADDRC2).
- The module reuses SPM857 (the SPM854 workfile builder) for the WRKSCH build.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Email address | SGM670 (active) | 10 |
| Date From | Not blank / zero | 01 |
| Date From | Valid DD/MM/YYYY (format, year range) | 02 / DAT506 message |
| Date To | Not blank / zero | 03 |
| Date To | Valid DD/MM/YYYY (format, year range) | 04 / DAT506 message |
| Date From | <= Date To | 05 |
| From/To span | 24-month limit commented out -- not enforced | 11 (never raised) |
| Run at Date | Blank only if time also blank | 06 |
| Run at Date | Valid (IDATE), year range (DAT506) | 06 / DAT506 message |
| Run at Date | Not before current date | 07 |
| Run at Time | 0 only when date blank; 0..235959; min/sec <= 59 | 08 / 09 |
| Run at Time | Future if run-at date is today | 09 |

## 11. Business Objects

- Course-income download date-range run (DDMMYYYY From/To)
- Per-school, per-base, per-course CSV row (WORKFILE)
- Course name/description resolution (SGMCCU + SGMCCT; "MISC" for misc types)
- Delivery targets (MENU55 0200/0214)
- Per-job workfile members (WRKSCH / WORKFILE / SGPOST1 / WRKDLC)

## 12. Database Analysis

### 12.1 SCHAUD -- School Audit Log (read, OPNQRYF)
Opened in the batch job with the month-year window; source of all CSV data.

### 12.2 WRKSCH -- School Course Income Workfile (update)
Per-job member cleared (CLRPFM), rebuilt by SPM857, re-keyed via OPNQRYF on (location,
base, reference, item).

### 12.3 WORKFILE -- CSV Output File (O, fixed 512)
Per-job member written by SPM203; source of the CSV attachment.

### 12.4 SGPOST1 -- Message Post File (read)
Per-job member source of the message file.

### 12.5 TBLSTR / SGMBSE -- School List / Course Base (K, read)
School name and base description (base level) for the CSV.

### 12.6 SGMCCU / SGMCCT -- Course Unit / Course Category (K, read)
Item to course number; course name and description for course transactions.

### 12.7 MENUPRF / MENUCTL (K, read)
User numeric identity; menu control.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: Date From/To (DDMMYYYY), run-at date/time. Processing: email gate, validation,
job submission; batch: SCHAUD OPNQRYF -> SPM857 WRKSCH build -> SPM203 CSV write ->
streamfile compose (DEV567/DEV584/DEV568/CPYTOIMPF) -> SMLFTPC1 delivery. Output:
delivered CSV + message files, MSGJOBQ notification, cleaned-up members and overrides.

## 14. User Interface Analysis

### 14.1 Screen SPM202FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| Date From | Input 8 numeric DD/MM/YYYY (EDTWRD); highlight (ind 23) on errors 01/02/05 |
| Date To | Input 8 numeric DD/MM/YYYY (EDTWRD); highlight (ind 24) on errors 03/04/05 |
| Run at Date | Input 8 numeric DD/MM/YYYY (EDTWRD); highlight (ind 31) on errors 06/07 |
| Run at Time | Input 6 numeric HH:MM:SS (EDTWRD); highlight (ind 32) on errors 08/09 |
| System date | 8 numeric display (with century) |
| Error line | 60-char red message (ERR) at 21,10 |
| Function keys | Cmd 01 Return, Cmd 07 Accept Selections |

## 15. Reports

No spooled reports from the interactive program. The batch job produces two delivered
files: a message file and a CSV attachment (per-school, per-base, per-course course
income). The CSV layout is defined in the SPM203 O-specs (section 3.5).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SPM202 | FRDT, TODT, XRUNDT, XRUNTM, CANCOD | Selection program | Available (staged) |
| SGM670 | user email flag | Email-address check (active) | Available (staged) |
| MENU16 | option 8228 | Resolve job queue | Available (CTLSRC) |
| MSGJOBQ | job name SPM203JQ | Notify job queued | Available (CTLSRC) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | dates | Date conversion / validation | Available (CTLSRC) |
| SGM525 | DDMMYYYY date, Y/N | Date format check | Not found |
| IDATE | run-at date, Y/N | Validate run-at date | Not found |
| MBRGET / ADDMBR / ZAPMBR | member | Workfile member name / add / delete | Not found |
| SPM857 | (none visible) | Build WRKSCH workfile (shared with SPM854) | Not found |
| SPM203 | FRDT, TODT, TITLE | Write CSV rows to WORKFILE | Available (staged) |
| DEV567 | title, CSV, member | Build CSV attachment name | Available (CTLSRC) |
| DEV584 | title, type, member, email, msg text | Compose email parts | Available (CTLSRC) |
| DEV568 | name, type, doc, option | Build streamfile names | Available (CTLSRC) |
| MENU55 | options 0200 / 0214 | Delivery targets | Not found |
| SMLFTPC1 | msg file, msg target, att type, att file, att target | FTP delivery | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SPM202FM | SCRN1 | Selection screen |

## 17. Error Handling

Errors are written to the 60-char red ERROR line (ERR record); indicators re-highlight the
offending input (23 From, 24 To, 31 run-at date, 32 run-at time). The email gate (error
10) blocks submission. Error 11 is defined but never raised (its check is commented
out). In the batch job, MONMSG CPF2817 aborts before the SMLFTPC1 upload if a required
file cannot be opened. No rollback is needed (the selection program writes no data
files).

## 18. Security

- No CLP auth call (SGM580/GETUSR) in SPM202CL; entry gated by calling menu + object
  authority.
- The email-address gate (SGM670 + error 10) is ACTIVE (BR-002).
- Delivery targets (MENU55 0200/0214) are system-wide options, not per-user.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Finance/Payroll menu] --> CLP[SPM202CL controller]
    CLP --> RPG[SPM202 selection program]
    RPG --> S670[SGM670 email check]
    RPG --> D507[DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508]
    CLP --> M16[MENU16 option 8228]
    CLP --> SUB[SBMJOB SPM203JQ]
    CLP --> MJOBQ[MSGJOBQ]
    SUB --> JQ[SPM203JQ batch driver]
    JQ --> MBR[MBRGET / ADDMBR / ZAPMBR]
    JQ --> S857[SPM857 workfile builder]
    JQ --> S203[SPM203 CSV writer]
    S203 --> F1[TBLSTR / SGMBSE / SGMCCU / SGMCCT / WRKSCH read]
    S203 --> F2[WORKFILE write]
    JQ --> DEV[DEV567 / DEV584 / DEV568 compose]
    JQ --> M55[MENU55 0200 / 0214]
    JQ --> FTP[SMLFTPC1 upload]
```

| Level | Program | Role |
|---|---|---|
| 0 | SPM202CL | Controller (submit job) |
| 1 | SPM202 | Selection + validation + email gate |
| 1 | SPM203JQ | Batch driver |
| 2 | SPM857 / SPM203 | Builder (not staged) / CSV writer |
| 2 | DEV567 / DEV584 / DEV568 / MENU55 / SMLFTPC1 | Compose + delivery |
| 3 | date utils / SGM670 | Date conversion / validation / email check |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM202CL] --> RPG[SPM202]
    RPG --> DSPF[SPM202FM screen]
    RPG --> F1[MENUPRF / MENUCTL read]
    RPG --> S670[SGM670 email gate]
    CLP --> SUB[SBMJOB SPM203JQ]
    SUB --> JQ[SPM203JQ]
    JQ --> F2[SCHAUD read via OPNQRYF]
    JQ --> S857[SPM857]
    JQ --> S203[SPM203]
    S203 --> F3[WRKSCH / TBLSTR / SGMBSE / SGMCCU / SGMCCT read]
    S203 --> F4[WORKFILE write]
    JQ --> F5[streamfiles via CPYTOIMPF]
    JQ --> F6[SMLFTPC1 delivery]
```

## 21. Logical Architecture

Interactive selection RPG behind a CLP controller, submitting a batch job (SBMJOB) to a
configurable job queue. The batch driver (CL) opens SCHAUD with an OPNQRYF month-year
window, builds the workfile via the shared SPM857 builder (not staged), writes the CSV
via SPM203, composes streamfiles with DEV567/DEV584/DEV568 and CPYTOIMPF, and delivers
them to a mail server with SMLFTPC1. Per-job workfile members (ADDMBR/ZAPMBR) isolate
concurrent runs.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.8 |

## 23. Technical Observations

### 23.1 Code Complexity
Low. The selection program is a validation cascade (email gate, date range, run-at
date/time) largely cloned from SPM165 with the span check commented out. The CSV writer
(SPM203) is a single-pass group-accumulate loop with three lookups (school, base, course)
and one detail row template.

### 23.2 Notable Patterns
- Named indicators (KA return, KG accept).
- ERR message pattern (E-spec, MOVELERR,n ERROR).
- OPNQRYF-based extraction in CL (month-year window built from the 8-digit dates with the
  day dropped).
- Per-job workfile-member pattern (MBRGET/ADDMBR/OVRDBF/ZAPMBR, DLTOVR *ALL).
- Fixed-width CSV via O-specs (512-byte rows, quoted/comma fields).
- CPYTOIMPF to streamfile + SMLFTPC1 for mail delivery.
- Reuse of SPM857 (the SPM854 workfile builder) across modules.

### 23.3 Missing Documentation
- SPM857 (workfile builder): not staged -- CSV school/base/course population "Unable to
  determine from source code.".
- SMLFTPC1, MENU55, SGM525, IDATE and the member utilities: not staged; behaviour
  documented only by call parameters.

### 23.4 Commented-out / removed code and quirks
- The 24-month span check (error 11, with the 88 normalisation) is fully commented out;
  error 11 is dead. No "To <= current date" check exists.
- Interactive branch (GOTO INTERACT) commented in SPM202CL.
- DSPF record TEXT is stale: "Event performance reporting selection screen".
- &TITLE in SPM203JQ is declared but never assigned; the effective title is set by
  SPM203 GETTTL (pass-by reference) from the MSG text 'YMS Course Income From' / 'To' and
  the From/To date values.
- The WRKDLC per-job member is created by the driver but not opened by SPM203; its role
  is "Unable to determine from source code.".
- SGMBSE is chained at base level only (sub-base/category/sub-category forced to 0); the
  base description shown is the base-level description.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHAUD | Read (OPNQRYF); physical definition not staged |
| WRKSCH, WORKFILE, SGPOST1 | Update/read (per-job members); definitions not staged |
| WRKDLC | Member created; not opened by the staged writer |
| TBLSTR, SGMBSE, SGMCCU, SGMCCT | Read (key); definitions not staged |
| MENUPRF, MENUCTL | Read |

### A.2 Programs

| Program | Availability |
|---|---|
| MENU16, MSGJOBQ, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, DEV567, DEV584, DEV568 | Available (CTLSRC) |
| SGM670 | Available (staged) |
| SPM202, SPM202CL, SPM203, SPM203JQ | Available (staged) |
| SPM857 | Not found (shared with SPM854) |
| MBRGET, ADDMBR, ZAPMBR | Not found |
| SGM525, IDATE, MENU55, SMLFTPC1 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM202FM | Available (staged) |

### A.4 Printer Files

None referenced.

### A.5 Summary

15 callee programs, 11 database files, 1 display file, 0 printer files referenced. Not
found: SPM857, MBRGET/ADDMBR/ZAPMBR, SGM525, IDATE, MENU55, SMLFTPC1.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM202CL.CLP | 63 | 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM202CL.CLP |
| SPM202.RPG | 323 | 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM202.RPG |
| SPM202FM.DSPF | 77 | 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM202FM.DSPF |
| SPM203JQ.CLP | 164 | 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM203JQ.CLP |
| SPM203.RPG | 252 | 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\SPM203.RPG |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S520) |

## Appendix D: Program Call Matrix

### SPM202CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM202 | Start selection program | Own folder |
| MENU16 | Option 8228 job queue | CTLSRC (available) |
| SPM203JQ | Batch job (via SBMJOB) | Own folder |
| MSGJOBQ | Notify SPM203JQ queued | CTLSRC (available) |

### SPM202.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM670 | Email check (active) | _SUBPROGRAMS (available) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date utils | CTLSRC (available) |
| SGM525 | Date format check | Not found |
| IDATE | Validate run-at date | Not found |

### SPM203JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET / ADDMBR | Per-job member name / add | Not found |
| SPM857 | Build WRKSCH workfile | Not found |
| SPM203 | Write CSV rows to WORKFILE | Own folder |
| DEV567 / DEV584 / DEV568 | Compose names / email | CTLSRC (available) |
| MENU55 | Options 0200 / 0214 targets | Not found |
| SMLFTPC1 | FTP delivery | Not found |
| ZAPMBR | Delete workfile members | Not found |

### SPM203.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| (no CALLs; file lookups only) | -- | -- |

---
## Provenance

Module S520 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\ (batch S516-S520, agent log
05_OUTPUT\_BUILDLOG_S516_S520.md).
