# SPM854 -- Course Income Extract and Download
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S518.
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

Course Income Extract and Download (module S518) lets a finance user enter an extract
month (YYYYMM) and an optional run-at date/time, and submit (or schedule) a batch job that
extracts the month's course-income data from the school audit log, writes it to an extract
workfile, and delivers the extract (as a TXT attachment) plus a message file to configured
mail server locations via FTP. The interactive program (SPM854) is a single-field selection
screen behind the controller (SPM854CL). The batch driver (SPM855JQ) creates per-job
workfile members, opens SCHAUD with an OPNQRYF month window, builds the workfile via SPM857
(not staged), writes the extract via SPM858 (not staged), composes the streamfiles, and
uploads them with SMLFTPC1.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SPM854_Course_Income_Extract\SPM854CL.clp | 60 | Controller: call SPM854, submit SPM855JQ |
| 01_SOURCE_FILE\SPM854_Course_Income_Extract\SPM854.rpg | 279 | Selection screen + validation |
| 01_SOURCE_FILE\SPM854_Course_Income_Extract\SPM854FM.dspf | 70 | Screen SPM854FM (record SCRN1) |
| 01_SOURCE_FILE\_SUBPROGRAMS\SPM855JQ.clp | 100 | Batch driver: OPNQRYF SCHAUD, build/extract, compose, FTP |

### 1.2 Scope

In scope: selection screen, month and run-at validation, job submission, the batch
extraction/delivery driver. Out of scope: SPM857 (workfile builder) and SPM858 (extract
writer) -- not staged -- and the delivery programs DEV584/DEV568/SMLFTPC1 internals
(CTLSRC available for DEV584/DEV568; SMLFTPC1 not staged).

## 2. Program Overview

### 2.1 SPM854CL.clp (controller)

Declares cancel code, report YM (6 numeric + char), run-at date/time (numeric and char),
and job-queue variables (option lookup for 8228). It CALLs SPM854 with (REPYM, XRUNDT,
XRUNTM, CANCOD). If CANCOD = 'KA' it ends. Otherwise it reads option 8228 from MENU16 for
the job queue, converts REPYM to char, and -- if the run-at date is non-zero -- submits
job SPM855JQ (CALL SPM855JQ PARM(REPYMC)) with SCDDATE/SCDTIME (scheduled); otherwise it
submits immediately (label SCREEN1). It then CALLs MSGJOBQ with job name 'SPM855JQ '. An
interactive branch (GOTO INTERACT) is commented out.

### 2.2 SPM854.rpg (selection program, OPM)

*ENTRY PLIST receives report YM (6 numeric), run-at date/time and cancel code. Opens
SPM854FM (workstation), MENUCTL, MENUPRF (K). Chains MENUCTL, chains MENUPRF on the user
ID (indicator 97) and stores the user's numeric identity (INUSR#). Initialises QDWNYN to
blanks; the SGM670 email check and its validation are commented out (03124C). INIT gets
the system date (DATGET), converts it to YYYYMMDD (DAT507) and derives the system month
(WSYSYM). Main loop at tag START: EXFMT SCRN1, clear error, Cmd 01 (KA) returns with
cancel 'KA'; the QDWNYN IFNE 'Y' block exists but its body is commented; validate report
YM (blank, format, year range, <= system month), validate run-at date/time, Cmd 07 (KG)
sets cancel 'OK'. Error record ERR (8 messages). The RPG header incorrectly names the
program "SPM826" (a copy from an earlier program -- see section 23.4).

### 2.3 SPM854FM.dspf (screen)

Record SCRN1, 24x80, function keys CF01/CF07, KEEP, BLINK, MSGLOC(24), PRINT. Title "SPM854"
and "Course Income Extract & Download" (TTL from the RPG). Fields: Extract Month
(WREPYM, 6 numeric, EDTCDE 4, hint "(YYYYMM)", indicator 23), system date (SCDATE 8
numeric display), Run at Date (WWRUND 8 numeric, EDTWRD, indicator 31), Run at Time
(WRUNTM 6 numeric, indicator 32). Error line (60-char, indicator 21, BL). Help lines
"Cmd 01 = Return", "Cmd 07 = Accept Selections". The record TEXT still reads "Event
performance reporting selection screen" (stale).

### 2.4 SPM855JQ.clp (batch driver)

PGM PARM(&REPYMC) -- the report month as 6 char. Declares option, streamfile, target and
email variables; the mail title is 'Course Income Download'. It generates a unique member
(MBRGET) and adds/overrides per-job members of SGPOST1, SCGIRX and WRKSCH (shared). It
decomposes REPYMC into year and month, forces the day window to 01-31 of the month, and
opens SCHAUD via OPNQRYF with the selection "centre indicator = 1 AND transaction date >=
MMDD01 AND transaction date <= MMDD31". It clears the WRKSCH member, CALLs SPM857 (builds
WRKSCH; not staged), releases SCHAUD, re-keys WRKSCH on the full key (location, base,
sub-base, category, sub-category, reference, item) and CALLs SPM858 (writes SCGIRX; not
staged). It then composes the email (DEV584: title, TXT type, member, user email, two
message-text parts), builds the message streamfile name (DEV568 option 36, MSG type) and
copies SGPOST1 to it (CRLF, fixed), builds the attachment streamfile name (DEV568 option
37, TXT type, agent 3) and copies SCGIRX to it (LF, PC ASCII). MONMSG CPF2817 aborts
before mail send. It reads option 0200 (MENU55) for the message target and 0214 for the
attachment target, and CALLs SMLFTPC1 (MSGFIL, MSGTAR, ATTTYP 'TXT', ATTFIL, ATTTAR). It
closes the re-keyed file and deletes the three members (ZAPMBR). The header comments
reference SMLFTPCL and CHGAUT; the actual call is SMLFTPC1 with five parameters.

## 3. Functional Specification

### 3.1 Extract-month selection

- WREPYM (6 numeric YYYYMM) entered. Blank/zero raises error 01. The month is converted
  to the 1st of the month and validated for format (SGM525, error 02) and year range
  (DAT506, its own message). The month must not be greater than the system month (error
  03).

### 3.2 Run-at date/time selection

- Both zero -> validations skipped (immediate run). Date blank with time set -> error 04.
  Invalid date -> error 04 (IDATE); invalid year range -> DAT506 message; date before
  current date -> error 05. Time zero with date set -> error 06; time out of range or
  bad minute/second -> error 07; same-day past time -> error 07.

### 3.3 Email gate (disabled)

- QDWNYN initialised to blanks; CALL SGM670 and the IFNE 'Y' validation body (error 8)
  are commented out (03124C). No email requirement is enforced.

### 3.4 Accept and job submission

- Cmd 07 sets cancel 'OK'. The CLP resolves the job queue (option 8228, MENU16), submits
  job SPM855JQ (scheduled if a run-at date is set), and notifies via MSGJOBQ 'SPM855JQ '.

### 3.5 Batch extraction and delivery (SPM855JQ)

- Per-job members of SGPOST1/SCGIRX/WRKSCH created and overridden.
- SCHAUD OPNQRYF with the month day window (01-31) and centre = 1; WRKSCH cleared.
- SPM857 builds WRKSCH (not staged); WRKSCH re-keyed on the full key; SPM858 writes
  SCGIRX (not staged).
- DEV584/DEV568 compose the email and the two streamfile names; CPYTOIMPF copies SGPOST1
  (message, CRLF) and SCGIRX (attachment, LF, PC ASCII).
- MENU55 options 0200/0214 supply the delivery targets; SMLFTPC1 uploads both files.
- Members deleted on completion; CPF2817 aborts before mail send.

## 4. Logical Application Structure

- Controller CLP -> selection RPG (one screen, one subroutine INIT) -> on accept submit
  batch job.
- Batch: CL driver (SPM855JQ) -> OPNQRYF SCHAUD -> builder (SPM857, not staged) ->
  extractor (SPM858, not staged) -> streamfile compose (DEV584/DEV568 + CPYTOIMPF) ->
  delivery (MENU55 + SMLFTPC1).
- No spooling from the selection program; the only outputs are the delivered files and the
  job-queue notification.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The CLP shows the selection screen. The user enters the extract month and an optional
run-at date/time. On Enter the program validates the month (blank, format, year range,
not future) and the run-at date/time; on Cmd 07 it returns 'OK'. The CLP resolves the job
queue and submits SPM855JQ (scheduled or immediate), then notifies. The job creates its
workfile members, opens SCHAUD for the month window, builds WRKSCH via SPM857, writes the
SCGIRX extract via SPM858, composes the message and attachment streamfiles, uploads them
via SMLFTPC1 to the MENU55 targets, and deletes the members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start SPM854CL] --> B[Call SPM854 selection screen]
    B --> C{Command key}
    C -- Cmd01 Return --> Z[End]
    C -- Enter --> D[Validate extract month and run-at date/time]
    D -- error --> E[Show error, re-highlight month or run-at fields]
    E --> B
    D -- ok --> F{Cmd07 Accept}
    F -- no --> B
    F -- yes --> G[Resolve job queue option 8228]
    G --> H{Run-at date set}
    H -- yes --> I[Submit SPM855JQ scheduled]
    H -- no --> J[Submit SPM855JQ immediately]
    I --> K[MSGJOBQ notify SPM855JQ]
    J --> K
    K --> Z
    I --> L[Batch: create per-job members SGPOST1, SCGIRX, WRKSCH]
    J --> L
    L --> M[OPNQRYF SCHAUD month window, centre = 1]
    M --> N[SPM857 build WRKSCH]
    N --> O[Re-key WRKSCH, SPM858 write SCGIRX extract]
    O --> P[Build message and attachment streamfiles]
    P --> Q[Read targets MENU55 0200 and 0214]
    Q --> R[SMLFTPC1 upload message and attachment]
    R --> S[Delete workfile members]
    S --> Z
```

## 6. Decision Logic

| Decision | Test | Outcome |
|---|---|---|
| Cancel vs accept | CANCOD = 'KA' vs 'OK' | CLP ends vs submits job |
| Report month blank | WREPYM = 0 | error 01 |
| Report month format | SGM525 on day-01 date | error 02 |
| Report month year range | DAT506 | DAT506 message |
| Report month future | WREPYM > WSYSYM | error 03 |
| Run-at skip | date = 0 and time = 0 | skip validations |
| Run-at date blank | WWRUND = 0 (time set) | error 04 |
| Run-at date valid | IDATE / DAT506 | error 04 / DAT506 message |
| Run-at date past | century/date < current | error 05 |
| Run-at time zero | WRUNTM = 0 (date set) | error 06 |
| Run-at time range | 0..235959, min/sec <= 59 | error 07 |
| Run-at time past today | date = today and time < now | error 07 |
| Job scheduling | run-at date non-zero | scheduled vs immediate |
| Mail delivery | CPF2817 caught | abort before SMLFTPC1 |

## 7. State Transitions

No record state transitions. The only state is the per-run workfile lifecycle: members
created (ADDMBR) -> WRKSCH cleared/rebuilt/re-keyed, SCGIRX written -> members deleted
(ZAPMBR).

## 8. Business Rules

### BR-001: The controller performs no explicit authority check
SPM854CL contains no call to SGM580 or GETUSR. Entry authorisation is enforced by the
calling menu and IBM i object authority, not by this module.
Source: SPM854CL.clp full text.

### BR-002: The email-address gate is disabled
MENUPRF is chained for the user's numeric identity and QDWNYN is initialised to blanks;
the SGM670 call and its validation (error 8) are fully commented out (03124C). The IFNE
'Y' test remains but its body does nothing; error 8 is defined but never raised.
Source: SPM854.rpg lines 36-38, 42-48, 62-65; ERR line 8.

### BR-003: The extract month is mandatory and must be a valid YYYYMM
Blank/zero raises error 01; format (SGM525) error 02; year range via DAT506 (its own
message).
Source: SPM854.rpg lines 68-105.

### BR-004: The extract month cannot be in the future
WREPYM must not be greater than the system month (error 03).
Source: SPM854.rpg lines 106-111; INIT lines 259-266.

### BR-005: Run-at date/time rules
Both zero skips validation; blank date with time set raises error 04; invalid date
error 04; year range via DAT506; date before current date error 05; zero time with date
error 06; out-of-range time or bad minute/second error 07; same-day past time error 07.
Source: SPM854.rpg lines 116-221.

### BR-006: The job is submitted to a configurable job queue, optionally scheduled
Option 8228 (MENU16) resolves the queue; SCDDATE/SCDTIME when a run-at date is set;
MSGJOBQ notifies 'SPM855JQ '.
Source: SPM854CL.clp lines 36-57.

### BR-007: The batch job creates its own per-job workfile members
MBRGET/ADDMBR/OVRDBF for SGPOST1, SCGIRX and WRKSCH (shared); ZAPMBR at the end.
Source: SPM855JQ.clp lines 44-50, 97-99.

### BR-008: The month window is applied to the school audit read
REPYMC decomposed to year/month; day window forced to 01-31; SCHAUD OPNQRYF with
"centre = 1 AND transaction date in window"; WRKSCH member cleared.
Source: SPM855JQ.clp lines 51-62.

### BR-009: The workfile is built and the extract is written by companion programs
SPM857 (not staged) builds WRKSCH; WRKSCH re-keyed on the full key; SPM858 (not staged)
writes SCGIRX. Extract scope is "Unable to determine from source code.".
Source: SPM855JQ.clp lines 63-67.

### BR-010: The download files are composed as streamfiles
DEV584 composes the email (title 'Course Income Download', TXT, member, user email, two
message-text parts); DEV568 builds the message name (option 36) and attachment name
(option 37, agent 3); CPYTOIMPF copies SGPOST1 (CRLF, fixed) and SCGIRX (LF, PC ASCII).
Source: SPM855JQ.clp lines 68-82.

### BR-011: Delivery targets come from menu options and the upload is via FTP
MENU55 option 0200 = message target, 0214 = attachment target; SMLFTPC1 uploads both;
CPF2817 aborts before mail send.
Source: SPM855JQ.clp lines 83-95.

### BR-012: The batch job cleans up its workfile members
ZAPMBR on SGPOST1, SCGIRX and WRKSCH at the end.
Source: SPM855JQ.clp lines 97-99.

## 9. User Stories

### US-001 | Choose the extract month

**As a** finance user
**I want to** enter the month for which to extract course income
**So that** the extraction covers exactly that month's transactions

Acceptance Criteria:
- The Extract Month is entered as 6 numeric digits (YYYYMM).
- A blank month shows error 01 "Report month must not be blank !".
- A malformed month shows error 02 "Report month must be in YYYYMM format.".
- A future month shows error 03 "Report month must be <= system month.".
- The batch job extracts the month's transactions from the school audit log (centre = 1,
  transaction day 01 to 31 of the month).

Source: SPM854.rpg lines 68-111; SPM855JQ.clp lines 51-62.

### US-002 | Schedule or run the extract immediately

**As a** finance user
**I want to** optionally schedule the extraction for a later date/time
**So that** the run happens when I want without me being at the terminal

Acceptance Criteria:
- Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) are optional; both zero = immediate.
- Blank date with time set -> error 04; invalid date -> error 04; past date -> error 05.
- Invalid time -> error 07; zero time with date set -> error 06; same-day past time ->
  error 07.
- With a run-at date the job is scheduled; job name SPM855JQ; queue from option 8228;
  MSGJOBQ notifies.

Source: SPM854.rpg lines 116-221; SPM854CL.clp lines 36-57.

### US-003 | Have the month's course income extracted into files

**As a** finance user
**I want to** the month's course income extracted into an attachment file and a message
file
**So that** another system or person can consume the data

Acceptance Criteria:
- The batch job creates per-job members and clears the school course-income workfile.
- SPM857 builds the workfile and SPM858 writes the extract; exact scope and row layout
  are "Unable to determine from source code." (both not staged).
- A message file (CRLF, fixed) is built from the post file; a TXT attachment (LF, PC
  ASCII) from the extract workfile; email title "Course Income Download".
- The workfile members are deleted on completion.

Source: SPM855JQ.clp lines 44-67, 68-82, 97-99.

### US-004 | Have the files delivered to the configured targets

**As a** finance user
**I want to** the files delivered to the configured mail server locations
**So that** the downstream system picks them up automatically

Acceptance Criteria:
- Targets come from menu options 0200 (message) and 0214 (attachment).
- SMLFTPC1 uploads the message file and the TXT attachment.
- A file open error (CPF2817) stops the job before any mail is sent.
- The email gate is commented out; the extract can run for a user without an email
  address.

Source: SPM855JQ.clp lines 83-95; SPM854.rpg lines 42-48, 62-65.

## 9A. Embedded ERD (Business View)

> **Module:** Course Income Extract and Download (SPM854CL / SPM854) -- S518
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SCHAUD, WRKSCH, SCGIRX, SGPOST1, MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Audit Log | SCHAUD | location + item + txn date | Source of course-income transactions |
| Workfile: School Course Income | WRKSCH | location+base+...+item | Per-job member cleared and rebuilt by SPM857 (not staged) |
| Course Income Extract | SCGIRX | (set by SPM858, not staged) | Per-job member; source of the TXT attachment |
| Message Post File | SGPOST1 | (post row) | Per-job member source of the message file |
| User Preference | MENUPRF | user | Chained at start for the user's numeric identity |
| Menu Control | MENUCTL | -- | Read at start |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_AUDIT_LOG ||--o{ SCHOOL_INCOME_WORKFILE : "summarized into"
    SCHOOL_INCOME_WORKFILE ||--o{ COURSE_INCOME_EXTRACT : "extracted by SPM858"
    COURSE_INCOME_EXTRACT ||--|| DOWNLOAD_ATTACHMENT : "copied to streamfile"
    MESSAGE_POST_FILE ||--|| DOWNLOAD_MESSAGE : "copied to streamfile"
    USER_PREFERENCE ||--o| SCHOOL_INCOME_WORKFILE : "user context for run"
    SCHOOL_AUDIT_LOG {
        string Location
        string Item
        string TransactionDate
        string CentreIndicator
    }
    SCHOOL_INCOME_WORKFILE {
        string Location
        string Base
        string SubBase
        string Category
        string SubCategory
        string Reference
        string Item
    }
    COURSE_INCOME_EXTRACT {
        string ExtractRow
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
| STXTYP | numeric | Transaction type |
| STRCEN | numeric | Centre indicator; batch selection requires = 1 |
| STXDAT | numeric | Transaction date; month day window (01-31) applied in the query |

#### 9A.3.2 Workfile: School Course Income (WRKSCH)

Per-job member (cleared and rebuilt by SPM857, not staged); re-keyed on the full key:
location, base, sub-base, category, sub-category, reference, item. Build rules "Unable to
determine from source code.".

#### 9A.3.3 Course Income Extract (SCGIRX)

Per-job member written by SPM858 (not staged); source of the TXT attachment (LF, PC
ASCII). Exact row layout: "Unable to determine from source code.".

#### 9A.3.4 Message Post File (SGPOST1)

Per-job member source of the message file (CRLF, fixed format).

#### 9A.3.5 User Preference (MENUPRF)

Chained at start for the user's numeric identity; the email gate (SGM670) that used it is
commented out.

### 9A.4 Relationship Descriptions

- **School Audit Log** records for the selected month (centre = 1) are summarized into the
  per-job **School Course Income Workfile** by SPM857 (not staged).
- The workfile is re-keyed and extracted into **Course Income Extract** (SCGIRX) by
  SPM858 (not staged).
- **Course Income Extract** and **Message Post File** are copied to streamfiles and
  delivered by SMLFTPC1 to the MENU55 0214/0200 targets.

### 9A.5 Key Design Notes

- SCHAUD is read through an OPNQRYF query in the batch job; the selection condition is
  built in CL.
- WRKSCH / SCGIRX / SGPOST1 are per-job members created (ADDMBR) and deleted (ZAPMBR)
  around the run.
- Streamfile names and the email composition are built by DEV568/DEV584.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Extract Month | Not blank / zero | 01 |
| Extract Month | Valid YYYYMM (day-01 date, year range) | 02 / DAT506 message |
| Extract Month | <= system month (not future) | 03 |
| Run at Date | Blank only if time also blank | 04 |
| Run at Date | Valid (IDATE), year range (DAT506) | 04 / DAT506 message |
| Run at Date | Not before current date | 05 |
| Run at Time | 0 only when date blank; 0..235959; min/sec <= 59 | 06 / 07 |
| Run at Time | Future if run-at date is today | 07 |
| Email address | SGM670 check commented out -- not enforced | 08 (never raised) |

## 11. Business Objects

- Course-income extract month run (YYYYMM)
- Course income extract file (SCGIRX -> TXT streamfile)
- Message file (SGPOST1 -> streamfile)
- Delivery targets (MENU55 0200/0214)
- Per-job workfile members (WRKSCH / SCGIRX / SGPOST1)

## 12. Database Analysis

### 12.1 SCHAUD -- School Audit Log (read, OPNQRYF)
Opened in the batch job with the month day window; source of all extract data.

### 12.2 WRKSCH -- School Course Income Workfile (update)
Per-job member cleared (CLRPFM), rebuilt by SPM857, re-keyed via OPNQRYF.

### 12.3 SCGIRX -- Course Income Extract Workfile (update)
Per-job member written by SPM858; source of the TXT attachment.

### 12.4 SGPOST1 -- Message Post File (read)
Per-job member source of the message file.

### 12.5 MENUPRF / MENUCTL (K, read)
User numeric identity; menu control.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A.2 for the mermaid source.

## 13. Data Flow

Input: extract month (YYYYMM), run-at date/time. Processing: validation, job submission;
batch: SCHAUD OPNQRYF -> SPM857 WRKSCH build -> SPM858 SCGIRX write -> streamfile compose
(DEV584/DEV568/CPYTOIMPF) -> SMLFTPC1 delivery. Output: delivered message + TXT
attachment, MSGJOBQ notification, cleaned-up workfile members.

## 14. User Interface Analysis

### 14.1 Screen SPM854FM / SCRN1

| Field (business term) | Behaviour |
|---|---|
| Extract Month | Input 6 numeric YYYYMM (EDTCDE 4); highlight (ind 23) on errors 01-03 |
| Run at Date | Input 8 numeric DD/MM/YYYY (EDTWRD); highlight (ind 31) on errors 04/05 |
| Run at Time | Input 6 numeric HH:MM:SS (EDTWRD); highlight (ind 32) on errors 06/07 |
| System date | 8 numeric display (with century) |
| Error line | 60-char message (ERR) at 21,10 |
| Function keys | Cmd 01 Return, Cmd 07 Accept Selections |

## 15. Reports

No spooled reports from the interactive program. The batch job produces two delivered
files: a message file and a TXT attachment (the course-income extract). The attachment
row layout is "Unable to determine from source code." (SPM858 not staged).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Parameters | Purpose | Availability |
|---|---|---|---|
| SPM854 | REPYM, XRUNDT, XRUNTM, CANCOD | Selection program | Available (staged) |
| MENU16 | option 8228 | Resolve job queue | Available (CTLSRC) |
| MSGJOBQ | job name SPM855JQ | Notify job queued | Available (CTLSRC) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | dates | Date conversion / validation | Available (CTLSRC) |
| SGM525 | day-01 date, Y/N | DDMMYYYY format check | Not found |
| IDATE | run-at date, Y/N | Validate run-at date | Not found |
| SGM670 | user email flag | Email-address check -- call commented out | Available (staged) |
| MBRGET / ADDMBR / ZAPMBR | member | Workfile member name / add / delete | Not found |
| SPM857 | (none visible) | Build WRKSCH workfile | Not found |
| SPM858 | (none visible) | Write SCGIRX extract rows | Not found |
| DEV584 | title, type, member, email, msg text | Compose email parts | Available (CTLSRC) |
| DEV568 | name, type, doc, option | Build streamfile names | Available (CTLSRC) |
| MENU55 | options 0200 / 0214 | Delivery targets | Not found |
| SMLFTPC1 | msg file, msg target, att type, att file, att target | FTP delivery | Not found |

### 16.2 Display Files

| File | Records | Use |
|---|---|---|
| SPM854FM | SCRN1 | Selection screen |

## 17. Error Handling

Errors are written to the 60-char ERROR line (ERR record); indicators re-highlight the
offending input (23 month, 31 run-at date, 32 run-at time). Error 8 is defined but never
raised (the email check is commented out). In the batch job, MONMSG CPF2817 aborts before
the SMLFTPC1 upload if a required file cannot be opened. No rollback is needed (the
selection program writes no data files).

## 18. Security

- No CLP auth call (SGM580/GETUSR) in SPM854CL; entry gated by calling menu + object
  authority.
- The former email-address gate (SGM670 + error 8) is commented out and not enforced
  (BR-002).
- Delivery targets (MENU55 0200/0214) are system-wide options, not per-user.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Finance/Payroll menu] --> CLP[SPM854CL controller]
    CLP --> RPG[SPM854 selection program]
    RPG --> D507[DAT507 / DAT506 / DAT505 / IDATE / DATCHG / DATGET / DAT508]
    CLP --> M16[MENU16 option 8228]
    CLP --> SUB[SBMJOB SPM855JQ]
    CLP --> MJOBQ[MSGJOBQ]
    SUB --> JQ[SPM855JQ batch driver]
    JQ --> MBR[MBRGET / ADDMBR / ZAPMBR]
    JQ --> S857[SPM857 workfile builder]
    JQ --> S858[SPM858 extract writer]
    JQ --> DEV[DEV584 / DEV568 compose]
    JQ --> M55[MENU55 0200 / 0214]
    JQ --> FTP[SMLFTPC1 upload]
```

| Level | Program | Role |
|---|---|---|
| 0 | SPM854CL | Controller (submit job) |
| 1 | SPM854 | Selection + validation |
| 1 | SPM855JQ | Batch driver |
| 2 | SPM857 / SPM858 | Builder / extractor (not staged) |
| 2 | DEV584 / DEV568 / MENU55 / SMLFTPC1 | Compose + delivery |
| 3 | date utils | Date conversion / validation |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM854CL] --> RPG[SPM854]
    RPG --> DSPF[SPM854FM screen]
    RPG --> F1[MENUPRF / MENUCTL read]
    CLP --> SUB[SBMJOB SPM855JQ]
    SUB --> JQ[SPM855JQ]
    JQ --> F2[SCHAUD read via OPNQRYF]
    JQ --> S857[SPM857]
    JQ --> S858[SPM858]
    JQ --> F3[WRKSCH / SCGIRX / SGPOST1 members]
    JQ --> F4[streamfiles via CPYTOIMPF]
    JQ --> F5[SMLFTPC1 delivery]
```

## 21. Logical Architecture

Interactive selection RPG behind a CLP controller, submitting a batch job (SBMJOB) to a
configurable job queue. The batch driver (CL) opens SCHAUD with an OPNQRYF month window,
builds and extracts workfiles via companion RPGs (not staged), composes streamfiles with
DEV584/DEV568 and CPYTOIMPF, and delivers them to a mail server with SMLFTPC1. Per-job
workfile members (ADDMBR/ZAPMBR) isolate concurrent runs.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.6 |

## 23. Technical Observations

### 23.1 Code Complexity
Low to moderate. The selection program is a short validation cascade (month, run-at
date/time). The batch driver is a linear CL sequence: member setup, OPNQRYF, two companion
calls (not staged), streamfile composition, and FTP delivery.

### 23.2 Notable Patterns
- Named indicators (KA return, KG accept).
- ERR message pattern (E-spec, MOVELERR,n ERROR).
- OPNQRYF-based extraction in CL (month day window built with string concatenation).
- Per-job workfile-member pattern (MBRGET/ADDMBR/OVRDBF/ZAPMBR).
- CPYTOIMPF to streamfile + SMLFTPC1 for mail delivery.

### 23.3 Missing Documentation
- SPM857 (workfile builder) and SPM858 (extract writer): not staged -- extract scope and
  content "Unable to determine from source code.".
- SMLFTPC1, MENU55, SGM525, IDATE and the member utilities: not staged; behaviour
  documented only by call parameters.

### 23.4 Commented-out / removed code
- SGM670 email-address check: CALL and validation body commented out (03124C); QDWNYN
  remains initialised to blanks and the IFNE 'Y' skeleton is left in place; error 8
  defined but never raised.
- Interactive branch (GOTO INTERACT) commented in SPM854CL.
- RPG header names the program "SPM826" with a 6 Oct 2004 date -- a copy-paste quirk from
  an earlier program; the file is SPM854 (header comment dated 3 Feb 2005 in the CLP).
- DSPF record TEXT is stale: "Event performance reporting selection screen".
- SPM855JQ header comments reference SMLFTPCL and CHGAUT; the active call is SMLFTPC1
  (five parameters).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHAUD | Read (OPNQRYF); physical definition not staged |
| WRKSCH, SCGIRX, SGPOST1 | Update/read (per-job members); definitions not staged |
| MENUPRF, MENUCTL | Read |

### A.2 Programs

| Program | Availability |
|---|---|
| MENU16, MSGJOBQ, DAT505, DAT506, DAT507, DAT508, DATCHG, DATGET, DEV584, DEV568 | Available (CTLSRC) |
| SGM670 | Available (staged; call commented out) |
| SPM854, SPM855JQ | Available (staged) |
| SPM857, SPM858 | Not found |
| MBRGET, ADDMBR, ZAPMBR | Not found |
| SGM525, IDATE, MENU55, SMLFTPC1 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM854FM | Available (staged) |

### A.4 Printer Files

None referenced.

### A.5 Summary

14 callee programs, 6 database files, 1 display file, 0 printer files referenced. Not
found: SPM857, SPM858, MBRGET/ADDMBR/ZAPMBR, SGM525, IDATE, MENU55, SMLFTPC1.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM854CL.clp | 60 | 01_SOURCE_FILE\SPM854_Course_Income_Extract\SPM854CL.clp |
| SPM854.rpg | 279 | 01_SOURCE_FILE\SPM854_Course_Income_Extract\SPM854.rpg |
| SPM854FM.dspf | 70 | 01_SOURCE_FILE\SPM854_Course_Income_Extract\SPM854FM.dspf |
| SPM855JQ.clp | 100 | 01_SOURCE_FILE\_SUBPROGRAMS\SPM855JQ.clp |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S518) |

## Appendix D: Program Call Matrix

### SPM854CL.clp

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM854 | Start selection program | Own folder |
| MENU16 | Option 8228 job queue | CTLSRC (available) |
| SPM855JQ | Batch job (via SBMJOB) | _SUBPROGRAMS |
| MSGJOBQ | Notify SPM855JQ queued | CTLSRC (available) |

### SPM854.rpg

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM670 | Email check -- commented out | _SUBPROGRAMS (available) |
| DAT507 / DAT506 / DAT505 / DATCHG / DATGET / DAT508 | Date utils | CTLSRC (available) |
| SGM525 | Format check | Not found |
| IDATE | Validate run-at date | Not found |

### SPM855JQ.clp

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET / ADDMBR | Per-job member name / add | Not found |
| SPM857 | Build WRKSCH workfile | Not found |
| SPM858 | Write SCGIRX extract | Not found |
| DEV584 / DEV568 | Compose email / streamfile names | CTLSRC (available) |
| MENU55 | Options 0200 / 0214 targets | Not found |
| SMLFTPC1 | FTP delivery | Not found |
| ZAPMBR | Delete workfile members | Not found |

---
## Provenance

Module S518 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SPM854_Course_Income_Extract\ and 01_SOURCE_FILE\_SUBPROGRAMS\SPM855JQ.clp
(batch S516-S520, agent log 05_OUTPUT\_BUILDLOG_S516_S520.md).
