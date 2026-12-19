# SPM165 -- Course Income Download By Sch/Base
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S519.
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

Course Income Download By Sch/Base (module S519) lets a finance user with an email address
enter a From/To month range (YYYYMM) and an optional run-at date/time, and submit (or
schedule) a batch job that extracts the range's course income and delivers it as a
per-school, per-base CSV file (with a message file) to configured mail server locations via
FTP. The interactive program (SPM165) is a single-field-range selection screen behind the
controller (SPM165CL). The batch driver (SPM166JQ) creates per-job workfile members, opens
SCHAUD with an OPNQRYF From-To date window, builds the workfile via SPM167 (not staged),
and has SPM166 write the CSV rows to the WORKFILE member. It composes the streamfiles and
uploads them with SMLFTPC1.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM165CL.CLP | 63 | Controller: call SPM165, submit SPM166JQ |
| 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM165.RPG | 338 | Selection screen + validation |
| 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM165FM.DSPF | 79 | Screen SPM165FM (record SCRN1) |
| 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM166JQ.CLP | 167 | Batch driver: OPNQRYF SCHAUD, build, CSV, compose, FTP |
| 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM166.RPG | 744 | Write CSV rows (per school, per base) to WORKFILE |

### 1.2 Scope

In scope: selection screen, email gate, month-range and run-at validation, job submission,
the batch CSV writer (SPM166) and delivery driver. Out of scope: SPM167 (workfile builder
and base-list populator) -- not staged -- and delivery program internals (DEV567/DEV584/
DEV568 CTLSRC available; SMLFTPC1 not staged).

## 2. Program Overview

### 2.1 SPM165CL.CLP (controller)

Declares cancel code, From/To YM (6 numeric + char each), run-at date/time (numeric and
char), and job-queue variables. It CALLs SPM165 with (FRYM, TOYM, XRUNDT, XRUNTM, CANCOD).
If CANCOD = 'KA' it ends. Otherwise it reads option 8228 from MENU16 for the job queue,
converts both months to char, and -- if the run-at date is non-zero -- submits job
SPM166JQ (CALL SPM166JQ PARM(FRYMC TOYMC)) with SCDDATE/SCDTIME (scheduled); otherwise it
submits immediately (label SCREEN1). It then CALLs MSGJOBQ with job name 'SPM166JQ '. An
interactive branch (GOTO INTERACT) is commented out.

### 2.2 SPM165.RPG (selection program, OPM)

*ENTRY PLIST receives From YM, To YM (6 numeric each), run-at date/time and cancel code.
Opens SPM165FM (workstation), MENUCTL, MENUPRF (K). Chains MENUCTL, chains MENUPRF on the
user ID (indicator 97) and stores the user's numeric identity (INUSR#). Initialises
QDWNYN to blanks and CALLs SGM670 (email check); if the user has no email address error 8
is shown. INIT gets the system date (DATGET), converts it to YYYYMMDD (DAT507) and derives
the system month (WSYSYM). Main loop at tag START: EXFMT SCRN1, clear error, Cmd 01 (KA)
returns with cancel 'KA'; the QDWNYN IFNE 'Y' check re-shows error 8; validate From month
(blank, format, year range), validate To month (blank, format, year range), To <= system
month, From <= To, 24-month span check (with the 88-normalisation), validate run-at
date/time, Cmd 07 (KG) sets cancel 'OK'. Error record ERR (12 messages).

### 2.3 SPM165FM.dspf (screen)

Record SCRN1, 24x80, function keys CF01/CF07, KEEP, BLINK, MSGLOC(24), PRINT. Title
"SPM165" and "Course Income Download By Sch/Base" (TTL from the RPG). Fields: Year/Mth
From (WFRYM, 6 numeric, EDTWRD "    /  ", hint "(YYYYMM)", indicator 23), To (WTOYM, 6
numeric, indicator 24), system date (SCDATE 8 numeric display), Run at Date (WWRUND 8
numeric, indicator 31), Run at Time (WRUNTM 6 numeric, indicator 32). Error line (60-char
red, indicator 21). Help lines "Cmd 01 = Return", "Cmd 07 = Accept Selections". The record
TEXT is stale ("Event performance reporting selection screen").

### 2.4 SPM166JQ.CLP (batch driver)

PGM PARM(&FRYMC &TOYMC) -- From/To months as 6 char. Declares streamfile, target, email
and title variables. It generates a unique member (MBRGET) and adds/overrides per-job
members of SGPOST1, WORKFILE, WRKDLC (shared) and WRKSCH (shared). It decomposes the From
month to day 01 and the To month to day 31, opens SCHAUD via OPNQRYF with the selection
"centre indicator = 1 AND transaction date >= From day 01 AND transaction date <= To day
31", clears the WRKSCH member, CALLs SPM167 (builds WRKSCH and populates WRKDLC; not
staged), releases SCHAUD, re-keys WRKSCH on the full key (location, base, sub-base,
category, sub-category, reference, item) and CALLs SPM166 with (FRYM, TOYM, TITLE). It
then builds the CSV attachment name (DEV567: title, CSV, member), composes the email
(DEV584), builds the message streamfile name (DEV568 option 36, MSG) and copies SGPOST1 to
it (CRLF, fixed), builds the attachment streamfile name (DEV568 option 37, CSV) and copies
WORKFILE to it (LF, PC ASCII). MONMSG CPF2817 aborts before mail send. It reads option 0200
(MENU55) for the message target and 0214 for the attachment target, and CALLs SMLFTPC1
(MSGFIL, MSGTAR, ATTTYP 'CSV', ATTFIL, ATTTAR). At the end it releases all overrides
(DLTOVR *ALL) and deletes the four members (ZAPMBR). Note: &TITLE is declared but never
assigned in the CLP; the title actually used is set by SPM166's GETTTL via pass-by
reference (see section 23.4).

### 2.5 SPM166.RPG (CSV writer, OPM)

*ENTRY PLIST receives From YM, To YM and the title (pass-by reference). Opens MENUCTL,
WRKSCH (IF, re-keyed), WRKDLC (K), TBLSTR (K), SGMBSE (K) and writes WORKFILE (O, fixed
512). E-specs: MSG (message text 'YMS Course Income From Month' / 'To'), BSE (12 base
numbers), BTOT (12 base amounts, 10,2). Subroutines: INIT (menu control, DATE10/DAT507
system date), GETTTL (build the title from the MSG text and the From/To months), GETBDS
(read the WRKDLC base list; each non-zero entry chained to SGMBSE for the base name; up to
12 bases loaded into BSE01..BSE12; count in WBCNT), INTVAL (zero all accumulators), GETAMT
(copy the 12 base totals into the row fields and accumulate the school total), PRTREC
(select the detail row template ADDRC6..ADDRC12 by the base count). Main GETDTA: read
WRKSCH in order; flag misc-transaction types (04/24/44, indicator 31, unused in output);
on the first record or a school change, resolve the school name from TBLSTR, compute the
amount (amount x quantity) per record, accumulate per base via the 12-base lookup, and
write the school's CSV row (header rows ADDRC0/ADDRC1 written once at start).

## 3. Functional Specification

### 3.1 Email gate

- QDWNYN initialised to blanks; CALL SGM670; if 'N' error 8 is shown before the screen and
  re-shown on every Enter. Active in this module.

### 3.2 Month-range selection

- WFRYM/WTOYM (6 numeric YYYYMM). From blank -> 01; format -> 02; year range via DAT506.
  To blank -> 09; format -> 10; year range via DAT506. To > system month -> 03. From > To
  -> 11. Span: numeric difference, subtract 88 once if above 88, error 12 if still >= 24.

### 3.3 Run-at date/time selection

- Both zero -> skip (immediate). Date blank with time set -> 04; invalid date -> 04; year
  range via DAT506; date before current -> 05. Time zero with date -> 06; out of range or
  bad minute/second -> 07; same-day past time -> 07.

### 3.4 Accept and job submission

- Cmd 07 sets cancel 'OK'. The CLP resolves the job queue (option 8228, MENU16), submits
  SPM166JQ (scheduled if a run-at date is set), and notifies via MSGJOBQ 'SPM166JQ '.

### 3.5 Batch CSV build and delivery (SPM166JQ / SPM166)

- Per-job members of SGPOST1/WORKFILE/WRKDLC/WRKSCH created and overridden.
- SCHAUD OPNQRYF with the From-To day window and centre = 1; WRKSCH cleared; SPM167 builds
  WRKSCH and populates WRKDLC (not staged); WRKSCH re-keyed on the full key.
- SPM166: build title (GETTTL); load base names from WRKDLC via SGMBSE (up to 12, GETBDS);
  read WRKSCH, accumulate per-base amounts (amount x quantity) and school total per
  school; resolve school name via TBLSTR; write header rows (ADDRC0 title row, ADDRC1
  column row) and one detail row per school (template chosen by base count).
- DEV567/DEV584/DEV568 compose the names; CPYTOIMPF copies SGPOST1 (message, CRLF) and
  WORKFILE (CSV, LF, PC ASCII).
- MENU55 options 0200/0214 supply the targets; SMLFTPC1 uploads both; CPF2817 aborts
  before mail send; DLTOVR *ALL and ZAPMBR clean up.

## 4. Logical Application Structure

- Controller CLP -> selection RPG (one screen, INIT subroutine) -> on accept submit batch
  job.
- Batch: CL driver (SPM166JQ) -> OPNQRYF SCHAUD -> builder (SPM167, not staged) -> CSV
  writer (SPM166) -> streamfile compose (DEV567/DEV584/DEV568 + CPYTOIMPF) -> delivery
  (MENU55 + SMLFTPC1).
- No spooling from the interactive program; outputs are the delivered files and the
  job-queue notification.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP shows the selection screen. The user enters the From/To months and an optional
run-at date/time. If the user has no email address, error 8 blocks submission. On Enter
the program validates the months and run-at date/time; on Cmd 07 it returns 'OK'. The CLP
resolves the job queue and submits SPM166JQ (scheduled or immediate), then notifies. The
job creates its workfile members, opens SCHAUD for the From-To window, builds WRKSCH and
the WRKDLC base list via SPM167, writes the CSV via SPM166, composes the message and CSV
streamfiles, uploads them via SMLFTPC1 to the MENU55 targets, and releases overrides and
deletes the members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM165CL] --> B[Call SPM165 selection screen]
    B --> C{Command key}
    C -- Cmd01 Return --> Z[End]
    C -- Enter --> D{User has email address}
    D -- no --> E[Show error 8, re-prompt]
    E --> B
    D -- yes --> F[Validate From/To months and run-at date/time]
    F -- error --> G[Show error, re-highlight fields]
    G --> B
    F -- ok --> H{Cmd07 Accept}
    H -- no --> B
    H -- yes --> I[Resolve job queue option 8228]
    I --> J{Run-at date set}
    J -- yes --> K[Submit SPM166JQ scheduled]
    J -- no --> L[Submit SPM166JQ immediately]
    K --> M[MSGJOBQ notify SPM166JQ]
    L --> M
    M --> Z
    K --> N[Batch: create per-job members SGPOST1, WORKFILE, WRKDLC, WRKSCH]
    L --> N
    N --> O[OPNQRYF SCHAUD From-To window, centre = 1]
    O --> P[SPM167 build WRKSCH and WRKDLC base list]
    P --> Q[Re-key WRKSCH, SPM166 write CSV rows to WORKFILE]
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
| Email gate | QDWNYN = 'Y' | 'N': error 8, block submission |
| From month blank | WFRYM = 0 | error 01 |
| From month format | SGM525 on day-01 date | error 02 |
| From month year range | DAT506 | DAT506 message |
| To month blank | WTOYM = 0 | error 09 |
| To month format | SGM525 on day-01 date | error 10 |
| To month year range | DAT506 | DAT506 message |
| To month future | WTOYM > WSYSYM | error 03 |
| From after To | WFRYM > WTOYM | error 11 |
| Span > 24 months | (To - From, minus 88 once if > 88) >= 24 | error 12 |
| Run-at skip | date = 0 and time = 0 | skip validations |
| Run-at date blank | WWRUND = 0 (time set) | error 04 |
| Run-at date valid | IDATE / DAT506 | error 04 / DAT506 message |
| Run-at date past | century/date < current | error 05 |
| Run-at time zero | WRUNTM = 0 (date set) | error 06 |
| Run-at time range | 0..235959, min/sec <= 59 | error 07 |
| Run-at time past today | date = today and time < now | error 07 |
| Job scheduling | run-at date non-zero | scheduled vs immediate |
| School change in CSV | STRLOC differs from previous | write previous school row |
| Base column template | WBCNT = 6..12 | select ADDRC6..ADDRC12 |
| Mail delivery | CPF2817 caught | abort before SMLFTPC1 |

## 7. State Transitions

No record state transitions. The only state is the per-run workfile lifecycle: members
created (ADDMBR) -> WRKSCH cleared/rebuilt, WORKFILE written -> overrides released
(DLTOVR *ALL) and members deleted (ZAPMBR).

## 8. Business Rules

### BR-001: The controller performs no explicit authority check
SPM165CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM165CL.CLP full text.

### BR-002: The user must have an email address (gate active)
SGM670 is called at start; without an email address error 8 is shown before the screen and
on every Enter, blocking submission. (Active here; commented out in the SPM854 module.)
Source: SPM165.RPG lines 41-47, 61-64; ERR line 8.

### BR-003: The From month is mandatory and must be a valid YYYYMM
Blank/zero raises error 01; format (SGM525) error 02; year range via DAT506 (its own
message).
Source: SPM165.RPG lines 67-104.

### BR-004: The To month is mandatory and must be a valid YYYYMM
Blank/zero raises error 09; format (SGM525) error 10; year range via DAT506 (its own
message).
Source: SPM165.RPG lines 107-144.

### BR-005: The To month cannot be in the future
WTOYM must not be greater than the system month (error 03).
Source: SPM165.RPG lines 145-150; INIT lines 314-321.

### BR-006: The From month cannot be after the To month
WFRYM > WTOYM raises error 11.
Source: SPM165.RPG lines 151-156.

### BR-007: The range is limited to 24 months (with a year-wrap normalisation quirk)
WDIFFM = To - From (numeric YYYYMM); if > 88 subtract 88 once; if still >= 24 raise error
12. Multi-year span behaviour beyond the literal logic is "Unable to determine from
source code.".
Source: SPM165.RPG lines 157-166.

### BR-008: Run-at date/time rules
Both zero skips validation; blank date with time set raises error 04; invalid date
error 04; year range via DAT506; date before current date error 05; zero time with date
error 06; out-of-range time or bad minute/second error 07; same-day past time error 07.
Source: SPM165.RPG lines 168-277.

### BR-009: The job is submitted to a configurable job queue, optionally scheduled
Option 8228 (MENU16) resolves the queue; SCDDATE/SCDTIME when a run-at date is set;
MSGJOBQ notifies 'SPM166JQ '.
Source: SPM165CL.CLP lines 38-60.

### BR-010: The batch job creates its own per-job workfile members
MBRGET/ADDMBR/OVRDBF for SGPOST1, WORKFILE, WRKDLC (shared) and WRKSCH (shared); DLTOVR
*ALL and ZAPMBR at the end.
Source: SPM166JQ.CLP lines 56-64, 162-167.

### BR-011: The From/To month range is applied to the school audit read
From month decomposed to day 01, To month to day 31; SCHAUD OPNQRYF with "centre = 1 AND
transaction date within window"; WRKSCH member cleared.
Source: SPM166JQ.CLP lines 66-89.

### BR-012: The workfile is built by a companion program
SPM167 (not staged) builds WRKSCH and populates the WRKDLC base list; WRKSCH re-keyed on
the full key. Build rules "Unable to determine from source code.".
Source: SPM166JQ.CLP lines 90-96.

### BR-013: The CSV carries one row per school with up to 12 base columns
The WRKDLC base list (non-zero entries) is chained to SGMBSE for names; up to 12 bases
(BSE01..BSE12) become the column headings. WRKSCH is read in order; per school, the amount
(amount x quantity) is accumulated per base via the 12-base lookup; the school total is
the sum; the row is written when the school changes; school name/number from TBLSTR.
Source: SPM166.RPG GETBDS lines 238-313; GETDTA lines 74-130; GETAMT lines 153-195.

### BR-014: The CSV rows are fixed 512-byte, comma-separated, quoted
WORKFILE is fixed 512. Header row 1 (ADDRC0): "YMS Course Income", "From Month", From YM,
"To", To YM. Header row 2 (ADDRC1): "School Name", "School", "School Total" and the base
names. Detail rows (ADDRC6..ADDRC12 by base count): school name, school number, school
total, per-base amounts -- each field double-quoted, comma-separated.
Source: SPM166.RPG F-spec WORKFILE O 512; O-specs lines 316-740.

### BR-015: A misc-transaction flag is set but unused in the staged writer
For transaction types 04/24/44 indicator 31 (Misc.Txn) is set, otherwise cleared; no
staged output logic consumes it. Effect on the CSV: "Unable to determine from source
code.".
Source: SPM166.RPG GETDTA lines 82-88.

### BR-016: The download files are composed as streamfiles
DEV567 builds the CSV attachment name; DEV584 composes the email; DEV568 builds the
message name (option 36, MSG) and attachment name (option 37, CSV); CPYTOIMPF copies
SGPOST1 (CRLF, fixed) and WORKFILE (LF, PC ASCII).
Source: SPM166JQ.CLP lines 102-131.

### BR-017: Delivery targets come from menu options and the upload is via FTP
MENU55 option 0200 = message target, 0214 = attachment target; SMLFTPC1 uploads both;
CPF2817 aborts before mail send.
Source: SPM166JQ.CLP lines 133-160.

### BR-018: The batch job cleans up its workfile members
DLTOVR *ALL then ZAPMBR on SGPOST1, WORKFILE, WRKDLC and WRKSCH.
Source: SPM166JQ.CLP lines 162-167.

## 9. User Stories

### US-001 | Choose the month range for the download

**As a** finance user
**I want to** enter the From and To months for the course income download
**So that** the download covers exactly the period I need

Acceptance Criteria:
- Year/Mth From and To are entered as 6 numeric digits (YYYYMM).
- A blank From month shows error 01; a malformed From month shows error 02.
- A blank To month shows error 09; a malformed To month shows error 10.
- A To month in the future shows error 03; a From month after the To month shows error 11.
- The batch job extracts transactions from day 01 of the From month to day 31 of the To
  month from the school audit log (centre indicator = 1).

Source: SPM165.RPG lines 67-156; SPM166JQ.CLP lines 66-89.

### US-002 | Schedule or run the download immediately

**As a** finance user
**I want to** optionally schedule the download for a later date/time
**So that** the run happens when I want without me being at the terminal

Acceptance Criteria:
- Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) are optional; both zero = immediate.
- A blank date with a time set shows error 04; an invalid date shows error 04; a past date
  shows error 05.
- An invalid time shows error 07; a zero time with a date set shows error 06; a past time
  on a same-day date shows error 07.
- With a run-at date the job is scheduled (SCDDATE/SCDTIME); job name SPM166JQ; queue from
  option 8228; MSGJOBQ notifies.

Source: SPM165.RPG lines 168-277; SPM165CL.CLP lines 38-60.

### US-003 | Receive the per-school, per-base course income as a CSV file

**As a** finance user
**I want to** the range's course income downloaded as a CSV file summarised by school and
base
**So that** I can analyse school course income in a spreadsheet

Acceptance Criteria:
- The CSV has two header rows: a title row ("YMS Course Income", From Month, To month) and
  a column row ("School Name", "School", "School Total", up to 12 base name columns).
- Each school has one row: school name, school number, school total, one amount per base
  (transaction amount x quantity accumulated per base).
- The school total equals the sum of the school's base amounts.
- The base column set comes from the per-job base list (up to 12 bases); which
  schools/bases are included is set by SPM167 ("Unable to determine from source code.").
- The attachment is delivered as CSV (LF, PC ASCII) with a message file (CRLF).

Source: SPM166.RPG O-specs lines 316-740; SPM166JQ.CLP lines 102-131.

### US-004 | Be required to have an email address

**As a** system administrator
**I want** only users with an email address to submit the download
**So that** the delivered files can be tied to a named recipient

Acceptance Criteria:
- At start, the user's email address is checked (SGM670).
- A user without an email address sees error 08 and cannot proceed to accept.

Source: SPM165.RPG lines 41-47, 61-64.

### US-005 | Be limited to a 24-month range

**As a** system data administrator
**I want** the download range limited to 24 months
**So that** extraction jobs stay bounded in size and run time

Acceptance Criteria:
- If the From/To span exceeds 24 months, error 12 is shown.
- The span is the numeric YYYYMM difference with a single 88 subtraction when above 88;
  behaviour beyond that is "Unable to determine from source code.".

Source: SPM165.RPG lines 157-166.

## 9A. Embedded ERD (Business View)

> **Module:** Course Income Download By Sch/Base (SPM165CL / SPM165) -- S519
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, WRKSCH, WRKDLC, WORKFILE, SGPOST1, TBLSTR, SGMBSE, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Audit Log | SCHAUD | location + item + txn date | Source of course-income transactions |
| School Course Income Workfile | WRKSCH | location+base+...+item | Per-job member cleared and rebuilt by SPM167 (not staged) |
| Base List Workfile | WRKDLC | base number (WSTORE) | Per-job member, up to 12 bases for the CSV columns |
| School List | TBLSTR | school # | School name/number for the CSV rows |
| Course Base | SGMBSE | base hierarchy | Base names for the CSV column headings |
| CSV Output File | WORKFILE | (row, fixed 512) | Per-job member written by SPM166; CSV attachment source |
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
    SCHOOL_LIST ||--|| SCHOOL : "name and number"
    BASE_LIST_WORKFILE }o--|| COURSE_BASE : "base number to name"
    COURSE_BASE ||--o{ SCHOOL_INCOME_WORKFILE : "base column"
    SCHOOL_INCOME_WORKFILE ||--o{ CSV_OUTPUT_FILE : "rows written by SPM166"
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
        string SubBase
        string Category
        string SubCategory
        string Reference
        string Item
        string TransactionType
    }
    BASE_LIST_WORKFILE {
        string BaseNumber
    }
    COURSE_BASE {
        string BaseNumber
        string BaseName
    }
    CSV_OUTPUT_FILE {
        string HeaderRow1
        string HeaderRow2
        string SchoolRow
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
| STXTYP | numeric | Transaction type (misc-income 04/24/44 flagged in the writer) |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date; From-To day window applied in the query |
| STRRET / STRQTY | numeric | Amount and quantity (multiplied for the per-base amounts) |

#### 9A.3.2 School Course Income Workfile (WRKSCH)

Per-job member (cleared and rebuilt by SPM167, not staged); re-keyed on the full key:
location, base, sub-base, category, sub-category, reference, item. Build rules "Unable to
determine from source code.".

#### 9A.3.3 Base List Workfile (WRKDLC)

Per-job member (populated by SPM167, not staged); SPM166 reads the base numbers (WSTORE,
non-zero), chains each to SGMBSE for the name, up to 12 bases.

#### 9A.3.4 CSV Output File (WORKFILE)

Fixed 512-byte per-job output member; two header rows and one row per school
(name, number, school total, per-base amounts), comma-separated, double-quoted.

#### 9A.3.5 Message Post File (SGPOST1)

Per-job member source of the message file (CRLF, fixed format).

### 9A.4 Relationship Descriptions

- **School Audit Log** records in the From-To range (centre = 1) are summarized into the
  per-job **School Course Income Workfile** by SPM167 (not staged).
- The **Base List Workfile** maps each **Course Base** number to a name for the CSV
  column headings; each workfile record carries a **Course Base** value.
- SPM166 writes one row per **School** (name/number from the **School List**) into the
  **CSV Output File**, accumulating per-base amounts and the school total.
- **CSV Output File** and **Message Post File** are copied to streamfiles and delivered by
  SMLFTPC1 to the MENU55 0214/0200 targets.

### 9A.5 Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job; the selection condition is
  built in CL.
- WRKSCH / WRKDLC / WORKFILE / SGPOST1 are per-job members created (ADDMBR) and deleted
  (ZAPMBR) around the run; DLTOVR *ALL releases overrides at the end.
- The CSV row width is fixed at 512 bytes; the detail row template (ADDRC6..ADDRC12)
  varies with the base column count.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Email address | SGM670 (active) | 08 |
| Year/Mth From | Not blank / zero | 01 |
| Year/Mth From | Valid YYYYMM (format, year range) | 02 / DAT506 message |
| Year/Mth To | Not blank / zero | 09 |
| Year/Mth To | Valid YYYYMM (format, year range) | 10 / DAT506 message |
| Year/Mth To | <= system month (not in future) | 03 |
| Year/Mth To | >= Year/Mth From | 11 |
| From/To span | <= 24 months (88 normalisation once) | 12 |
| Run at Date | Blank only if time also blank | 04 |
| Run at Date | Valid (IDATE), year range (DAT506) | 04 / DAT506 message |
| Run at Date | Not before current date | 05 |
| Run at Time | 0 only when date blank; 0..235959; min/sec <= 59 | 06 / 07 |
| Run at Time | Future if run-at date is today | 07 |

## 11. Business Objects

- Course-income download month-range run (YYYYMM From/To)
- Per-school, per-base CSV row (WORKFILE)
- Base list for CSV columns (WRKDLC, up to 12)
- Delivery targets (MENU55 0200/0214)
- Per-job workfile members (WRKSCH / WRKDLC / WORKFILE / SGPOST1)

## 12. Database Analysis

### 12.1 SCHAUD -- School Audit Log (read, OPNQRYF)
Opened in the batch job with the From-To day window; source of all CSV data.

### 12.2 WRKSCH -- School Course Income Workfile (update)
Per-job member cleared (CLRPFM), rebuilt by SPM167, re-keyed via OPNQRYF.

### 12.3 WRKDLC -- Base List Workfile (K, read)
Per-job member of base numbers (WSTORE); SPM166 chains each to SGMBSE for the column
headings (up to 12).

### 12.4 WORKFILE -- CSV Output File (O, fixed 512)
Per-job member written by SPM166; source of the CSV attachment.

### 12.5 SGPOST1 -- Message Post File (read)
Per-job member source of the message file.

### 12.6 TBLSTR / SGMBSE -- School List / Course Base (K, read)
School name/number and base names for the CSV.

### 12.7 MENUPRF / MENUCTL (K, read)
User numeric identity; menu control.

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: From/To months (YYYYMM), run-at date/time. Processing: email gate, validation, job
submission; batch: SCHAUD OPNQRYF -> SPM167 WRKSCH/WRKDLC build -> SPM166 CSV write ->
streamfile compose (DEV567/DEV584/DEV568/CPYTOIMPF) -> SMLFTPC1 delivery. Output:
delivered CSV + message files, MSGJOBQ notification, cleaned-up members and overrides.

## 14. User Interface Analysis

### 14.1 Screen SPM165FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| Year/Mth From | Input 6 numeric YYYYMM (EDTWRD); highlight (ind 23) on errors 01/02/03/11/12 |
| To | Input 6 numeric YYYYMM (EDTWRD); highlight (ind 24) on errors 03/09/10/11/12 |
| Run at Date | Input 8 numeric DD/MM/YYYY (EDTWRD); highlight (ind 31) on errors 04/05 |
| Run at Time | Input 6 numeric HH:MM:SS (EDTWRD); highlight (ind 32) on errors 06/07 |
| System date | 8 numeric display (with century) |
| Error line | 60-char red message (ERR) at 21,10 |
| Function keys | Cmd 01 Return, Cmd 07 Accept Selections |

## 15. Reports

No spooled reports from the interactive program. The batch job produces two delivered
files: a message file and a CSV attachment (per-school, per-base course income). The CSV
layout is defined in the SPM166 O-specs (section 3.5).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SPM165 | FRYM, TOYM, XRUNDT, XRUNTM, CANCOD | Selection program | Available (staged) |
| SGM670 | user email flag | Email-address check (active) | Available (staged) |
| MENU16 | option 8228 | Resolve job queue | Available (CTLSRC) |
| MSGJOBQ | job name SPM166JQ | Notify job queued | Available (CTLSRC) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 / DATE10 | dates | Date conversion / validation | Available (CTLSRC) |
| SGM525 | day-01 date, Y/N | YYYYMM format check | Not found |
| IDATE | run-at date, Y/N | Validate run-at date | Not found |
| MBRGET / ADDMBR / ZAPMBR | member | Workfile member name / add / delete | Not found |
| SPM167 | (none visible) | Build WRKSCH + WRKDLC base list | Not found |
| SPM166 | FRYM, TOYM, TITLE | Write CSV rows to WORKFILE | Available (staged) |
| DEV567 | title, CSV, member | Build CSV attachment name | Available (CTLSRC) |
| DEV584 | title, type, member, email, msg text | Compose email parts | Available (CTLSRC) |
| DEV568 | name, type, doc, option | Build streamfile names | Available (CTLSRC) |
| MENU55 | options 0200 / 0214 | Delivery targets | Not found |
| SMLFTPC1 | msg file, msg target, att type, att file, att target | FTP delivery | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SPM165FM | SCRN1 | Selection screen |

## 17. Error Handling

Errors are written to the 60-char red ERROR line (ERR record); indicators re-highlight the
offending input (23 From, 24 To, 31 run-at date, 32 run-at time). The email gate (error
8) blocks submission. In the batch job, MONMSG CPF2817 aborts before the SMLFTPC1 upload
if a required file cannot be opened. No rollback is needed (the selection program writes
no data files).

## 18. Security

- No CLP auth call (SGM580/GETUSR) in SPM165CL; entry gated by calling menu + object
  authority.
- The email-address gate (SGM670 + error 08) is ACTIVE (BR-002).
- Delivery targets (MENU55 0200/0214) are system-wide options, not per-user.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Finance/Payroll menu] --> CLP[SPM165CL controller]
    CLP --> RPG[SPM165 selection program]
    RPG --> S670[SGM670 email check]
    RPG --> D507[DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508]
    CLP --> M16[MENU16 option 8228]
    CLP --> SUB[SBMJOB SPM166JQ]
    CLP --> MJOBQ[MSGJOBQ]
    SUB --> JQ[SPM166JQ batch driver]
    JQ --> MBR[MBRGET / ADDMBR / ZAPMBR]
    JQ --> S167[SPM167 workfile builder]
    JQ --> S166[SPM166 CSV writer]
    S166 --> F1[TBLSTR / SGMBSE / WRKDLC / WRKSCH read]
    S166 --> F2[WORKFILE write]
    S166 --> D10[DATE10 / DAT507]
    JQ --> DEV[DEV567 / DEV584 / DEV568 compose]
    JQ --> M55[MENU55 0200 / 0214]
    JQ --> FTP[SMLFTPC1 upload]
```

| Level | Program | Role |
|---|---|---|
| 0 | SPM165CL | Controller (submit job) |
| 1 | SPM165 | Selection + validation + email gate |
| 1 | SPM166JQ | Batch driver |
| 2 | SPM167 / SPM166 | Builder (not staged) / CSV writer |
| 2 | DEV567 / DEV584 / DEV568 / MENU55 / SMLFTPC1 | Compose + delivery |
| 3 | date utils / SGM670 | Date conversion / validation / email check |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM165CL] --> RPG[SPM165]
    RPG --> DSPF[SPM165FM screen]
    RPG --> F1[MENUPRF / MENUCTL read]
    RPG --> S670[SGM670 email gate]
    CLP --> SUB[SBMJOB SPM166JQ]
    SUB --> JQ[SPM166JQ]
    JQ --> F2[SCHAUD read via OPNQRYF]
    JQ --> S167[SPM167]
    JQ --> S166[SPM166]
    S166 --> F3[WRKSCH / WRKDLC / TBLSTR / SGMBSE read]
    S166 --> F4[WORKFILE write]
    JQ --> F5[streamfiles via CPYTOIMPF]
    JQ --> F6[SMLFTPC1 delivery]
```

## 21. Logical Architecture

Interactive selection RPG behind a CLP controller, submitting a batch job (SBMJOB) to a
configurable job queue. The batch driver (CL) opens SCHAUD with an OPNQRYF From-To window,
builds workfiles via a companion RPG (not staged), writes the CSV via SPM166, composes
streamfiles with DEV567/DEV584/DEV568 and CPYTOIMPF, and delivers them to a mail server
with SMLFTPC1. Per-job workfile members (ADDMBR/ZAPMBR) isolate concurrent runs.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.8 |

## 23. Technical Observations

### 23.1 Code Complexity
Low to moderate. The selection program is a validation cascade (email gate, From/To
months, span, run-at date/time). The CSV writer (SPM166) has the most logic: 12-base
column handling, per-school accumulation, and 10 near-identical detail row templates
(ADDRC6..ADDRC12) generated per base count.

### 23.2 Notable Patterns
- Named indicators (KA return, KG accept).
- ERR message pattern (E-spec, MOVELERR,n ERROR).
- OPNQRYF-based extraction in CL (day window built with string concatenation).
- Per-job workfile-member pattern (MBRGET/ADDMBR/OVRDBF/ZAPMBR, DLTOVR *ALL).
- Fixed-width CSV via O-specs (512-byte rows, quoted/comma fields).
- CPYTOIMPF to streamfile + SMLFTPC1 for mail delivery.

### 23.3 Missing Documentation
- SPM167 (workfile builder, base-list populator): not staged -- CSV school/base population
  "Unable to determine from source code.".
- SMLFTPC1, MENU55, SGM525, IDATE and the member utilities: not staged; behaviour
  documented only by call parameters.

### 23.4 Commented-out / removed code and quirks
- Interactive branch (GOTO INTERACT) commented in SPM165CL.
- DSPF record TEXT is stale: "Event performance reporting selection screen".
- The 24-month check subtracts 88 at most once (year-wrap compensation for the numeric
  YYYYMM difference); behaviour for multi-year spans is "Unable to determine from source
  code.".
- &TITLE in SPM166JQ is declared but never assigned; the effective title is set by
  SPM166 GETTTL (pass-by reference) from the MSG text 'YMS Course Income From Month' and
  the From/To month values.
- Indicator 31 (Misc.Txn) is set in SPM166 for transaction types 04/24/44 but consumed
  nowhere in the staged writer.
- If more than 12 bases are present in WRKDLC, only the first 12 are used as columns;
  overflow handling is "Unable to determine from source code.".

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHAUD | Read (OPNQRYF); physical definition not staged |
| WRKSCH, WRKDLC, WORKFILE, SGPOST1 | Update/read (per-job members); definitions not staged |
| TBLSTR, SGMBSE | Read (key); definitions not staged |
| MENUPRF, MENUCTL | Read |

### A.2 Programs

| Program | Availability |
|---|---|
| MENU16, MSGJOBQ, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, DATE10, DEV567, DEV584, DEV568 | Available (CTLSRC) |
| SGM670 | Available (staged) |
| SPM165, SPM165CL, SPM166, SPM166JQ | Available (staged) |
| SPM167 | Not found |
| MBRGET, ADDMBR, ZAPMBR | Not found |
| SGM525, IDATE, MENU55, SMLFTPC1 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM165FM | Available (staged) |

### A.4 Printer Files

None referenced.

### A.5 Summary

16 callee programs, 9 database files, 1 display file, 0 printer files referenced. Not
found: SPM167, MBRGET/ADDMBR/ZAPMBR, SGM525, IDATE, MENU55, SMLFTPC1.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM165CL.CLP | 63 | 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM165CL.CLP |
| SPM165.RPG | 338 | 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM165.RPG |
| SPM165FM.DSPF | 79 | 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM165FM.DSPF |
| SPM166JQ.CLP | 167 | 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM166JQ.CLP |
| SPM166.RPG | 744 | 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\SPM166.RPG |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S519) |

## Appendix D: Program Call Matrix

### SPM165CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM165 | Start selection program | Own folder |
| MENU16 | Option 8228 job queue | CTLSRC (available) |
| SPM166JQ | Batch job (via SBMJOB) | Own folder |
| MSGJOBQ | Notify SPM166JQ queued | CTLSRC (available) |

### SPM165.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM670 | Email check (active) | _SUBPROGRAMS (available) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date utils | CTLSRC (available) |
| SGM525 | Format check | Not found |
| IDATE | Validate run-at date | Not found |

### SPM166JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET / ADDMBR | Per-job member name / add | Not found |
| SPM167 | Build WRKSCH + WRKDLC base list | Not found |
| SPM166 | Write CSV rows to WORKFILE | Own folder |
| DEV567 / DEV584 / DEV568 | Compose names / email | CTLSRC (available) |
| MENU55 | Options 0200 / 0214 targets | Not found |
| SMLFTPC1 | FTP delivery | Not found |
| ZAPMBR | Delete workfile members | Not found |

### SPM166.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 / DAT507 | System date | CTLSRC (available) |
| (no other CALLs; file lookups only) | -- | -- |

---
## Provenance

Module S519 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\ (batch S516-S520, agent log
05_OUTPUT\_BUILDLOG_S516_S520.md).
