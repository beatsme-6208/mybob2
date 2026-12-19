# SCH506 -- Post SCH Transactions to G/L
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module S523.
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12.4 |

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

Post SCH Transactions to G/L (module S523, programs SCH506CL / SCH506 / SCH506FM, with
batch companion SCH506JQ) is the trigger for posting school transactions to the general
ledger. The user selects a G/L batch wave (blank = all waves), a transaction date range
(from / to, both in the same month and year), and optionally a future "run at" date and
time. On Cmd 07 the RPG prompt screen returns to the CL controller, which submits a batch
job named SCH_GL_INT on the job queue returned by GETJQ; the job runs SCH506JQ, which
converts the character parameters back to numeric and calls SCH507 to create the G/L
journal ("gljent") member for each selected wave. The user can also maintain transaction
waves (Cmd 03, SCH500 / module S521) or search for a wave (Cmd 05, SCH501) directly from
the prompt screen.

All user-facing validation happens on the prompt screen; the heavy posting work happens
in the background job. The posting engine itself (SCH507) is not staged, so the journal
content it produces is "Unable to determine from source code."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506.RPG | 327 | Prompt screen: wave + date range + run-at input, full validation |
| 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506CL.CLP | 56 | CL controller: calls SCH506, submits the SCH_GL_INT batch job, shows job queue |
| 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506JQ.CLP | 26 | Batch companion: char-to-dec conversion, calls SCH507 |
| 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506FM.DSPF | 96 | Screen SCH506FM (single record SCRN1) |

### 1.2 Scope

In scope: the CL controller flow (cancel check, dec-to-char conversion, GETJQ, scheduled
vs immediate SBMJOB, MSGJOBQ), the prompt screen (start-up, Cmd 01 / Cmd 03 / Cmd 05,
wave validation, date range validation, run-at date/time validation, Cmd 07 return), the
batch companion parameter conversion, and the SCH507 call contract. Out of scope: SCH507
(posting engine, not staged), SCH501 (wave search, not staged), SCH500 internals (staged --
module S521), GETJQ (not staged), DATGET / DATCHG / DATE10 / DAT505 / IDATE / DAT506 /
MSGJOBQ internals (available utilities).

## 2. Program Overview

### 2.1 SCH506CL.CLP (CL controller -- the staged entry point)

- Variables: &XWAVE (DEC 2 0), &XFRDAT / &XTODAT (DEC 6 0), &XCMDKY (CHAR 6), char
  mirrors &XXWAVE / &XFDATE / &XTDATE / &XSCHDT / &XSCHTM, &JOBQ (CHAR 10).
- Flow: CALL PGM(SCH506) PARM(&XWAVE &XFRDAT &XTODAT &XCMDKY &XRUNDT &XRUNTM); if
  &XCMDKY = 'CANCEL' -> ENDPGM (no job); else CHGVAR dec-to-char conversions;
  CALL PGM(GETJQ) PARM(&JOBQ); if &XRUNDT and &XRUNTM both non-zero -> scheduled
  SBMJOB (SCDDATE / SCDTIME) else immediate SBMJOB, both CMD(CALL PGM(SCH506JQ)
  PARM(&XXWAVE &XFDATE &XTDATE)) JOB(SCH_GL_INT) JOBQ(&JOBQ); finally CALL PGM(MSGJOBQ)
  PARM('SCH_GL_INT').
- No auth program call exists in the CLP.

### 2.2 SCH506.RPG (prompt screen, OPM)

- F-spec: SCH506FM (workstation); SCHGLI (IF K, read); SCHGLIL1 (IF K, read; record
  RSCHGLI KRENAME GLIL1); MENUCTL (IF UC). ERR message subfile (8 x 60 chars).
- PLIST (6 params): XWAVE (wave), XFRYMD / XTOYMD (from / to dates, storage format),
  CANCOD (cancel code, 6A), XRUNDT (run-at date, storage format), XRUNTM (run-at time
  HHMMSS).
- Start-up: OPEN / CHAIN / CLOSE MENUCTL (indicator 90); CALL DATGET (QDATE, raw *DATE),
  CALL DATCHG (SYS to YMD) to obtain system date (XDATE) and century (XCENT); CALL
  DATE10 (SYSDAT for the header); initialise XWAVE / STRDTE / ENDDTE to 0, XRUNTM to 0,
  XXRUND (display run-at date) to SYSDAT (today), XRUNDT (parameter) to QDATE.
- Main loop: tag START (EXFMT SCRN1) clears the wave highlight (indicator 21) and the
  error line; no subroutines.
- Command keys: KA = Cmd 01 (MOVEL 'CANCEL' CANCOD, GOTO END); KC = Cmd 03 (CALL SCH500);
  KE = Cmd 05 (CALL SCH501, then CHAIN SCHGLI on the returned type, fill XWAVE on a
  non-zero hit); NKG at tag SKIP -> GOTO START (re-display); KG pass-through -> tag END
  -> SETON LR.

### 2.3 SCH506JQ.CLP (batch companion)

- PGM PARM(&XXWAVE &XFDATE &XTDATE) (CHAR 2 / 6 / 6); CHGVAR char-to-dec into &XWAVE
  (DEC 2 0) and &XFRDAT / &XTODAT (DEC 6 0); comment "to create a gljent member for each
  wave"; CALL PGM(SCH507) PARM(&XWAVE &XFRDAT &XTODAT); ENDPGM.

### 2.4 SCH506FM.DSPF (screen, 24 x 80, MSGLOC(24), PRINT)

- SCRN1: CF01 / CF03 / CF05 / CF07, KEEP. Title 'SCH506' (row 1) / 'Post School
  Transactions to G/L' (row 2, underlined); centred system name (CTLCTR, MENUCTL) row 1;
  'Date.:' + SYSDAT (8-digit dd/mm/yyyy, display) row 1, 'Time.:' + TIME row 2.
- 'Enter the following:' (row 5); Wave..: (row 7) XWAVE 2-digit zero-suppressed (EDTCDE
  Z) with text 'G/L Batch Wave#' and '(Blank = All)' beside it; highlights on indicator
  21.
- 'Transaction Date Range:' (row 10); From..: (row 12) STRDTE 8-digit dd/mm/yyyy (EDTWRD);
  To....: (row 14) ENDDTE 8-digit dd/mm/yyyy; highlights on indicators 22 / 23; format
  hints '(dd/mm/yyyy)' at rows 12 and 14.
- Run at Date.: (row 17) XXRUND 8-digit dd/mm/yyyy; Run at Time.: (row 18) XRUNTM
  6-digit hh:mm:ss (EDTWRD ' :  :  '); highlights on indicators 24 / 25.
- ERROR line (60A, row 20, blue/highlight); CTLSCR reference (MENUCTL) row 21; key hints:
  'Cmd 01 = Return', 'Cmd 03 = Maintain Txn Waves', 'Cmd 05 = Txn Waves Search'
  (rows 22-23), 'Cmd 07 = Accept' (row 22, pink).

## 3. Functional Specification

### 3.1 Start-up

Menu control record chained for screen headers (then closed); system date and century
retrieved (DATGET + DATCHG, used for the "not before today" checks); header date from
DATE10. The wave and both transaction dates are zeroed; the display run-at date is
pre-filled with today (DATE10) and the run-at time with zero.

### 3.2 Command keys

- Cmd 01 (Return): MOVEL 'CANCEL' into the cancel code and exit; the CLP ends without
  submitting anything.
- Cmd 03 (Maintain Txn Waves): CALL SCH500 (module S521) with no parameters; control
  returns to the screen on exit.
- Cmd 05 (Txn Waves Search): CALL SCH501 returning a wave type; a non-zero return is
  chained against SCHGLI (on type); a hit fills the Wave field with SCHBCH.

### 3.3 Validation (runs on every Enter)

1. Wave: non-zero -> CHAIN SCHGLIL1 (on wave); miss -> error 01, wave highlighted.
2. From date: DAT505 (split century/date), IDATE validity -> error 02 (From field);
   DAT506 year range -> DAT506 message text (From field).
3. To date: same three checks -> error 02 / DAT506 message (To field).
4. From vs To: both converted to storage format (DATCHG SYS to YMD); from after to ->
   error 03 on both date fields (indicators 22+23).
5. Same month/year: year-month part (DIV 100) compared; mismatch -> error 04 on both date
   fields.
6. Run-at skip: display run-at date zero AND run-at time zero -> skip to the exit check.
7. Run-at date: zero -> error 05; else DAT505 + IDATE -> error 05; DAT506 -> its own
   message; converted storage date before the current date -> error 06.
8. Run-at time: zero -> error 07; below 00:00:00 or above 23:59:59 -> error 08; minutes
   above 59 -> error 08; seconds above 59 -> error 08; run-at date is today and time is
   earlier than the current time -> error 08.

### 3.4 Accept (Cmd 07)

On a fully valid screen with Cmd 07, the program sets LR; the PLIST values (wave, from
date, to date, cancel code, run-at date, run-at time) return to the CLP. The CLP converts
the numerics to character, obtains the job queue (GETJQ), and submits the SCH_GL_INT job
(see 3.5). A plain Enter (NKG) instead redisplays the screen.

### 3.5 CLP job submission

- Scheduled (run-at date and time both non-zero): SBMJOB with SCDDATE = run-at date and
  SCDTIME = run-at time.
- Immediate (otherwise): SBMJOB with no schedule.
- Job: JOB(SCH_GL_INT) on JOBQ(&JOBQ), CMD(CALL PGM(SCH506JQ) PARM(wave, from, to)).
- The job runs SCH506JQ, which converts the three char parameters to decimal and calls
  SCH507 (not staged) -- per the SCH506JQ comment, this "create[s] a gljent member for
  each wave".
- Finally the CLP calls MSGJOBQ with 'SCH_GL_INT' to display the job queue status.

## 4. Logical Application Structure

```
SCH506CL (staged entry point, CL controller)
|-- CALL SCH506 (prompt screen)
|   |-- start-up: MENUCTL (chain), DATGET, DATCHG, DATE10
|   |-- Cmd01: cancel code 'CANCEL' -> end
|   |-- Cmd03: SCH500 (maintain txn waves, S521)
|   |-- Cmd05: SCH501 (wave search, not staged) + SCHGLI (chain)
|   |-- validation: SCHGLIL1 (wave), DAT505/IDATE/DAT506 (dates), DATCHG (convert)
|   +-- Cmd07: return values to CLP
|-- CANCEL check -> ENDPGM
|-- GETJQ (job queue lookup, not staged)
|-- SBMJOB SCH_GL_INT (scheduled or immediate)
|   +-- SCH506JQ -> SCH507 (posting engine, not staged)
+-- MSGJOBQ ('SCH_GL_INT' status)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user opens the module from the calling menu. The CLP calls the prompt screen, which
loads the menu header, the system date (header and for the "not before today" checks),
and the defaults: wave blank, both transaction dates blank, run-at date = today, run-at
time zero. The user enters the wave (or leaves it blank for all waves), the from/to
transaction dates, and optionally a future run-at date/time. Every Enter runs the
validation cascade (wave existence, date validity, from <= to, same month/year, run-at
date/time rules); failures highlight the relevant field and show the error line. Cmd 03
opens the wave maintenance module; Cmd 05 opens the wave search and fills the wave field.
On a valid Cmd 07, the values return to the CLP, which looks up the job queue (GETJQ),
submits the SCH_GL_INT batch job (scheduled when a run-at date and time were given,
immediately otherwise), and displays the job queue status (MSGJOBQ). The job runs
SCH506JQ, which calls SCH507 to create the G/L journal ("gljent") member for each
selected wave.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SCH506CL] --> B[CLP calls prompt screen SCH506]
    B --> C[Load menu header, system date, defaults: wave 0, dates blank, run-at date = today, run-at time 0]
    C --> D{Command key}
    D -- Cmd01 --> E[Cancel code CANCEL, CLP ends, no job]
    D -- Cmd03 --> F[Maintain Txn Waves via SCH500 - S521]
    F --> D
    D -- Cmd05 --> G[Wave search SCH501 fills wave field]
    G --> D
    D -- Enter or Cmd07 --> H[Validate wave, from/to dates, run-at date and time on every Enter]
    H -- wave not found --> I[Error 01]
    H -- bad date --> J[Error 02 or year-range message]
    H -- from after to --> K[Error 03]
    H -- different month/year --> L[Error 04]
    H -- bad or past run-at date --> M[Error 05 or 06]
    H -- bad run-at time --> N[Error 07 or 08]
    I --> D
    J --> D
    K --> D
    L --> D
    M --> D
    N --> D
    H -- valid, Enter pressed --> D
    H -- valid, Cmd07 pressed --> O[Return to CLP with wave, dates, cancel code, run-at values]
    O --> P[CLP gets job queue via GETJQ]
    P --> Q{Run at date and time entered}
    Q -- yes --> R[Submit SCH_GL_INT scheduled via SBMJOB]
    Q -- no --> S[Submit SCH_GL_INT immediately via SBMJOB]
    R --> T[Job runs SCH506JQ]
    S --> T
    T --> U[SCH506JQ calls SCH507 - creates gljent member per wave]
    P --> V[CLP shows job queue status via MSGJOBQ]
```

## 6. Decision Logic

### 6.1 Wave validation

XWAVE zero -> accepted (all waves). XWAVE non-zero -> CHAIN SCHGLIL1 on the wave; miss
(indicator 91) -> error 01, wave highlighted.

### 6.2 Date range validation

Each of from/to: DAT505 (century + 6-digit date), IDATE calendar check -> error 02;
DAT506 year-range check -> DAT506 message. Then both converted to storage format (DATCHG
SYS to YMD); from after to -> error 03; year-month parts (DIV 100) differ -> error 04.
Both date fields highlight (indicators 22+23) on errors 03/04.

### 6.3 Run-at validation

Display run-at date zero AND run-at time zero -> skip to exit (immediate run). Else:
date zero -> error 05; IDATE / DAT506 -> error 05 / year message; converted date before
today -> error 06; time zero -> error 07; time outside 000000-235959 or minutes/seconds
above 59 -> error 08; date is today and time earlier than now -> error 08.

### 6.4 Accept vs re-display

After the cascade, NKG (Cmd 07 not pressed) -> GOTO START (re-display). KG -> falls to
tag END -> SETON LR (values returned to CLP). Cmd 01 short-circuits with cancel code
'CANCEL' before any validation.

### 6.5 CLP scheduling

&XCMDKY = 'CANCEL' -> ENDPGM. Else dec-to-char conversions, GETJQ; &XRUNDT and &XRUNTM
both non-zero -> SBMJOB with SCDDATE/SCDTIME (scheduled); else SBMJOB immediate. JOBQ is
&JOBQ; job name fixed as SCH_GL_INT.

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Screen (no input) | Cmd 01 | CLP ends (cancel code 'CANCEL', no job) |
| Screen (no input) | Cmd 03 | SCH500 (maintain waves), then screen |
| Screen (no input) | Cmd 05 | SCH501 (wave search), then screen |
| Screen | Enter with invalid fields | Screen (error line + field highlight) |
| Screen | Enter with valid fields | Screen (re-displayed, no job) |
| Screen | Cmd 07 with valid fields | CLP: GETJQ -> SBMJOB SCH_GL_INT -> MSGJOBQ -> end |
| CLP (immediate) | run-at fields both zero | SCH_GL_INT submitted at once |
| CLP (scheduled) | run-at date and time non-zero | SCH_GL_INT submitted at the given date/time |

## 8. Business Rules

### BR-001: No auth program call exists in the staged entry point
The CL controller (SCH506CL) calls SCH506 directly with no preceding SGM580 / GETUSR
authority call, and the RPG program calls no authority program either. Access to this
module is enforced by the calling menu and IBM i object authority.
Source: SCH506CL.CLP lines 26-54 (no auth CALL); SCH506.RPG (no auth CALL).

### BR-002: The wave is optional; a blank wave means all waves
The Wave field may be left blank (zero), which the screen labels "(Blank = All)". If a
wave is entered, it must exist in the school transaction wave file (SCHGLIL1); a
non-existent wave raises error 01 "Invalid Wave entered."
Source: SCH506.RPG lines 85-92; SCH506FM.DSPF line 42; ERR line 320.

### BR-003: The from and to dates must be valid calendar dates
Each date is split (DAT505), checked for calendar validity (IDATE) and for an acceptable
year range (DAT506). An invalid from date raises error 02 "Invalid Date entered." on the
From field (or the DAT506 year-range message); the to date is checked the same way on
the To field.
Source: SCH506.RPG lines 94-150.

### BR-004: The from date cannot be after the to date
Both dates are converted to storage format (year-month-day with century, DATCHG SYS to
YMD) and compared; from after to raises error 03 "'From Date' cannot be after 'To Date'."
on both date fields.
Source: SCH506.RPG lines 152-190; ERR line 322.

### BR-005: The from and to dates must fall in the same month and year
The year-month part of each storage date (DIV 100) is compared; a mismatch raises error
04 "'From Date' and 'To Date' must be in the same MONTH/YEAR." on both date fields. A
posting run therefore always covers a slice of one calendar month.
Source: SCH506.RPG lines 192-202; ERR line 323.

### BR-006: The run-at date and time are optional together
If both the display run-at date and the run-at time are zero, the run-at validation is
skipped entirely and the batch job is submitted immediately (unscheduled).
Source: SCH506.RPG lines 204-209; SCH506CL.CLP lines 44-52 (immediate SBMJOB branch).

### BR-007: A run-at date, when entered, must be valid and not in the past
A zero run-at date raises error 05 "Invalid Run at Date entered." (this can only occur
if the time is entered without the date, since a blank pair skips validation); an
invalid calendar date (IDATE) raises the same error 05, and a year outside the accepted
range raises the DAT506 year-range message. A run-at date before the current date raises
error 06 "Run at Date cannot be before Current Date."
Source: SCH506.RPG lines 213-271; ERR lines 324-325.

### BR-008: A run-at time is required when a run-at date is entered
If a run-at date is present the time must be non-zero (error 07 "Run at Time can only be
0 if the Run at Date is blank."); it must be within 00:00:00 to 23:59:59 (error 08
"Invalid Run at Time entered."), with minutes not above 59 and seconds not above 59
(error 08); and if the run-at date is today, the time must not be earlier than the
current time (error 08).
Source: SCH506.RPG lines 273-310; ERR lines 326-327.

### BR-009: Accept submits a batch job named SCH_GL_INT
On a valid Cmd 07 the RPG program sets LR and the PLIST values (wave, from date, to
date, cancel code, run-at date, run-at time) return to the CLP. The CLP converts the
numerics to character, obtains a job queue name (GETJQ) and submits the job:
CMD(CALL PGM(SCH506JQ) PARM(wave, from, to)) with job name SCH_GL_INT. If a run-at date
and time were entered, the job is scheduled on that date/time (SCDDATE/SCDTIME);
otherwise it is submitted immediately. Finally the CLP displays the job queue status via
MSGJOBQ for job SCH_GL_INT.
Source: SCH506CL.CLP lines 30-54; SCH506.RPG lines 312-316.

Note on Enter vs Cmd 07: every Enter runs the full validation cascade. At the end of the
cascade, if Cmd 07 was NOT pressed (NKG), control goes back to the screen; only a valid
Cmd 07 falls through to the END tag, which sets LR so the values return to the CLP and
the job is submitted there.

### BR-010: The batch job chains SCH506JQ into SCH507
The scheduled/immediate job runs SCH506JQ, which converts the character parameters back
to decimal and calls SCH507 with wave, from date and to date. Per the SCH506JQ comment,
SCH507 "create[s] a gljent member for each wave". SCH507 is not staged; the journal
member name pattern and content are "Unable to determine from source code."
Source: SCH506JQ.CLP lines 18-24.

### BR-011: Cmd 03 opens the transaction wave maintenance module
Cmd 03 on the prompt screen calls SCH500 (Maint School Transaction Code, S521) with no
parameters; the user can create/edit/delete wave definitions and returns here on exit.
Source: SCH506.RPG lines 65-67.

### BR-012: Cmd 05 opens the wave search
Cmd 05 calls SCH501 (transaction wave search) returning a wave type; a non-zero return is
chained against SCHGLI (on type) and, on a hit, fills the Wave field with the wave
number (SCHBCH). SCH501 is not staged.
Source: SCH506.RPG lines 69-81.

### BR-013: Cmd 01 returns without submitting anything
Cmd 01 sets the cancel code to 'CANCEL' and ends the RPG program; the CLP sees 'CANCEL'
and ends without submitting any job. No job is created and no message is shown.
Source: SCH506.RPG lines 58-63; SCH506CL.CLP lines 30-32.

### BR-014: The run-at date defaults to today with a zero time
At start-up the wave and both transaction dates are zeroed, but the display run-at date
is pre-filled with the current system date (DATE10) and the run-at time with zero.
Because the skip-validation rule (BR-006) only applies when BOTH fields are zero, the
pre-filled date means the run-at validation always runs: pressing Cmd 07 with everything
at its default fails with error 07 ("Run at Time can only be 0 if the Run at Date is
blank.") unless the user either clears the run-at date (both fields then zero -> submit
immediately) or enters a valid future time. The header date is the system date (DATE10).
Source: SCH506.RPG lines 44-51 (initialisation), 204-209 (skip rule), 273-279 (error
07); SCH506FM.DSPF lines 74, 85-94.

## 9. User Stories

### US-001 | Be limited by menu and object authority

**As a** system security officer
**I want** the posting trigger to be reachable only through authorised menu paths
**So that** general ledger postings are initiated only by authorised users

Acceptance Criteria:
- SCH506CL calls the prompt screen directly with no SGM580 / GETUSR authority call; the
  staged entry point relies on the calling menu and IBM i object authority.
- The batch job (SCH_GL_INT) is submitted on a job queue obtained via GETJQ and runs
  under the submitting user's authority.

Source: SCH506CL.CLP lines 26-54; no auth CALL in SCH506.RPG.

### US-002 | Set up a posting run (wave + date range)

**As a** school finance user
**I want to** choose a G/L batch wave (or all waves) and a transaction date range, then
submit the posting
**So that** the month's school transactions are posted to the general ledger

Acceptance Criteria:
- Leaving the Wave field blank means all waves; entering a wave number that does not
  exist in the school transaction wave file shows error 01 "Invalid Wave entered."
- The From and To dates must be valid calendar dates (error 02), From must not be after
  To (error 03), and both must fall in the same month and year (error 04).
- The validation cascade runs on every Enter; a plain Enter with valid fields simply
  redisplays the screen.
- With a valid selection, Cmd 07 (Accept) returns to the controller, which submits the
  batch job SCH_GL_INT immediately (when the run-at fields are both zero) and shows the
  job queue status.
- The job runs SCH506JQ, which calls SCH507 to create the G/L journal ("gljent") member
  for each selected wave; the journal content is produced by the un-staged SCH507.

Source: SCH506.RPG lines 44-92, 94-202, 312-316; SCH506CL.CLP lines 43-54;
SCH506JQ.CLP lines 18-24.

### US-003 | Schedule the posting for a future date and time

**As a** school finance user
**I want to** schedule the posting run for a future date and time
**So that** the job runs unattended, e.g. overnight after the month-end close

Acceptance Criteria:
- With a Run at Date entered, the Run at Time is mandatory (error 07 when the time is
  zero).
- The Run at Date must be a valid calendar date (error 05) and not before the current
  date (error 06).
- The Run at Time must be within 00:00:00 to 23:59:59 (error 08); if the run-at date is
  today, a past time is rejected (error 08).
- On accept, the CLP submits the job with SCDDATE/SCDTIME set to the run-at date/time
  (scheduled SBMJOB).
- Note: the run-at date is pre-filled with today and the time with zero on first
  display, so the "run now" path requires clearing the run-at date (both fields zero
  skips run-at validation and submits immediately).

Source: SCH506.RPG lines 44-51, 204-310; SCH506CL.CLP lines 43-52.

### US-004 | Maintain transaction waves from the prompt screen

**As a** school finance user
**I want to** open the transaction wave maintenance module directly from the posting
prompt
**So that** I can fix a wave definition without leaving the posting flow

Acceptance Criteria:
- Cmd 03 (Maintain Txn Waves) opens the Maint School Transaction Code module (SCH500,
  S521) with no parameters.
- Returning from that module brings me back to the posting prompt screen.

Source: SCH506.RPG lines 65-67.

### US-005 | Search for a wave or leave without submitting

**As a** school finance user
**I want to** look up a wave number from the prompt screen, and to cancel without
submitting anything
**So that** I can find the right wave and safely abort a run I no longer want

Acceptance Criteria:
- Cmd 05 (Txn Waves Search) calls the wave search (SCH501); a found wave fills the Wave
  field; a zero return simply redisplays.
- Cmd 01 (Return) sets the cancel code 'CANCEL'; the controller ends without submitting
  any job and without further messages.

Source: SCH506.RPG lines 58-81; SCH506CL.CLP lines 30-32.

## 9A. Embedded ERD (Business View)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Transaction Wave Definition | SCHGLI (alias key SCHGLIL1) | Transaction type (SCHGLIL1 keyed by wave + type) | Read-only: wave existence check and wave search fill-in |
| Menu Control | MENUCTL | -- | Read: screen header text |
| G/L Journal Interface Member ("gljent") | Not staged | Unable to determine from source code. | Created by the un-staged posting engine SCH507 in the batch job; no staged program of this module references its physical file |

Note: SCHGLIL1 is not a separate file -- it is an alias keyed view (KRENAME in the
F-spec) of SCHGLI used for the wave-by-number existence check.

No file is written by any staged program of this module. All writes (the G/L journal
members) are performed by the un-staged SCH507 inside the SCH_GL_INT batch job.

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_GL_TXN_WAVE {
        string TransactionType PK
        string TransactionWaveNo PK
        string WaveDescription
    }
    GL_JOURNAL_MEMBER {
        string MemberName
        string WaveNumber
        string TransactionDateRange
    }
    SCHOOL_GL_TXN_WAVE }o--o{ GL_JOURNAL_MEMBER : "posting run creates journal per wave"
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Transaction Wave Definition (SCHGLI / SCHGLIL1)

| Field | Type | Business meaning |
|---|---|---|
| SCHTYP | char(2) | Transaction type (primary key of SCHGLI) |
| SCHBCH | numeric(2,0) | G/L batch wave number (SCHGLIL1 keys on this, plus type) |
| SCHDSC | char(30) | Wave description |

Read-only here; maintained by the companion module S521 (SCH500). The wave number entered
on the prompt screen (blank = all waves) is existence-checked against the SCHGLIL1 alias
key when non-zero.

Field layout inferred from program usage in SCH506.RPG; the physical file definition is
not staged.

#### 9A.3.2 G/L Journal Interface Member ("gljent")

The batch job SCH_GL_INT runs SCH506JQ, which calls SCH507. Per the SCH506JQ comment,
SCH507 "create[s] a gljent member for each wave". SCH507 is not staged, so:

| Field | Type | Business meaning |
|---|---|---|
| (unresolved) | Unable to determine from source code. | Member naming pattern, journal file, field layout and transaction selection are all in the un-staged SCH507 |

#### 9A.3.3 Menu Control (MENUCTL)

Standard menu-control record (chained once at start-up, then closed); provides the centred
system name and screen title displayed on the prompt screen.

### 9A.4 Relationship Descriptions

- The posting run (wave selection + transaction date range) selects one or more
  **School Transaction Wave Definition** records; the un-staged posting engine then
  produces a **G/L Journal Interface Member** for each selected wave.
- The wave number on the prompt screen, when non-zero, must reference a wave definition
  (existence checked via the SCHGLIL1 alias key); a miss raises error 01 "Invalid Wave
  entered."
- All relationships are application-enforced only; no database-level constraints exist in
  the staged source.

### 9A.5 Key Design Notes

- The staged programs of this module are strictly read-only on database files: SCHGLI is
  chained for validation, MENUCTL for the header.
- The actual data-producing side of the module (the journal members) sits entirely in the
  un-staged SCH507, invoked through the SCH_GL_INT batch job (SCH506JQ).
- The prompt screen holds no persistent state of its own: wave, dates and run-at values
  are returned to the CLP as parameters and consumed by the batch job only.

## 10. Validation Rules

| ID | Screen | Field / Condition | Check | Error |
|---|---|---|---|---|
| V-001 | SCRN1 | Wave | Zero (all waves), or exists in the wave file (SCHGLIL1 chain) | 01 |
| V-002 | SCRN1 | From Date | Calendar-valid (IDATE); acceptable year range (DAT506) | 02 / year-range msg |
| V-003 | SCRN1 | To Date | Calendar-valid (IDATE); acceptable year range (DAT506) | 02 / year-range msg |
| V-004 | SCRN1 | From vs To | From must not be after To | 03 |
| V-005 | SCRN1 | From / To month-year | Both dates in the same month and year | 04 |
| V-006 | SCRN1 | Run at Date | Zero with zero time = skip; if entered: non-zero, calendar-valid, not before today | 05 / 06 / year-range msg |
| V-007 | SCRN1 | Run at Time | Required when a Run at Date is present; within 00:00:00-23:59:59; minutes and seconds not above 59; not in the past when the date is today | 07 / 08 |

## 11. Business Objects

- **Posting Run** -- the transient object created on the prompt screen: wave (or all
  waves) + transaction date range (one month slice) + optional run-at date/time; passed
  to the CLP and then to the batch job.
- **School Transaction Wave** -- the reference object (SCHGLI / SCHGLIL1) the run is
  validated against.
- **G/L Journal Interface Member ("gljent")** -- the output object produced per wave by
  the un-staged SCH507.

## 12. Database Analysis

### 12.1 SCHGLI (keyed read)

Chained on transaction type (SCHTYP) after the Cmd 05 wave search to confirm the returned
wave type exists. Physical definition not staged.

### 12.2 SCHGLIL1 (keyed read, alias of SCHGLI)

Alias keyed view (KRENAME) of SCHGLI keyed by wave number (+ type); chained on Enter when
the wave field is non-zero for the existence check. Physical definition not staged.

### 12.3 MENUCTL (read)

Chained once at start-up for the centred system name (MENUCTL in CTLSRC is available).
Physical definition staged as program source, not as DDS.

### 12.4 ERD Diagram

See section 9A.2 (Figure 4, `diagrams/fig4_erd.jpg`, mermaid source there).

No database file is written by any staged program of this module; the G/L journal file
written by SCH507 is not staged ("Unable to determine from source code.").

## 13. Data Flow

1. Screen: wave + from/to dates (typed / SCH501 via Cmd 05) + run-at date/time ->
   validation (SCHGLIL1, DAT505 / IDATE / DAT506, DATCHG) -> PLIST return on valid Cmd 07
   (wave, from, to, cancel code, run-at date, run-at time).
2. CLP: dec-to-char conversion -> GETJQ -> SBMJOB SCH_GL_INT (scheduled with SCDDATE /
   SCDTIME, or immediate) -> MSGJOBQ status display.
3. Batch: SCH506JQ char-to-dec -> CALL SCH507 (wave, from, to) -> gljent member per wave
   (not staged).

## 14. User Interface Analysis

### 14.1 SCRN1 -- Posting Prompt (SCH506FM, record format: SCRN1)

- Title block: 'SCH506' (row 1) / 'Post School Transactions to G/L' (row 2, underlined);
  centred system name (MENUCTL) row 1; 'Date.:' + system date (dd/mm/yyyy, DATE10) row 1,
  'Time.:' + system time row 2.
- 'Enter the following:' (row 5).
- Wave..: (row 7, col 36): 2-digit zero-suppressed entry (EDTCDE Z); text 'G/L Batch
  Wave#'; '(Blank = All)' displayed beside the field (row 7, col 41); highlighted when
  rejected (indicator 21).
- 'Transaction Date Range:' (row 10); From..: (row 12) and To....: (row 14): 8-digit
  dd/mm/yyyy date fields (EDTWRD) with '(dd/mm/yyyy)' format hints at rows 12 and 14;
  highlights on indicators 22 / 23 (both highlight on from-vs-to errors).
- Run at Date.: (row 17): 8-digit dd/mm/yyyy field (EDTWRD), '(dd/mm/yyyy)' hint;
  highlighted on indicator 24. Run at Time.: (row 18): 6-digit hh:mm:ss field (EDTWRD
  ' :  :  '); highlighted on indicator 25.
- Error line (row 20): 60-character message.
- CTLSCR reference (MENUCTL) row 21; key hints: 'Cmd 01 = Return', 'Cmd 03 = Maintain
  Txn Waves' (row 22), 'Cmd 05 = Txn Waves Search' (row 23), 'Cmd 07 = Accept' (row 22,
  pink).
- DSPF attributes: MSGLOC(24), CHGINPDFT(CS), KEEP, PRINT.

## 15. Reports

No report file is used by the staged programs. The only batch artefact is the SCH_GL_INT
job itself (G/L journal members produced by SCH507, not staged). The CLP's MSGJOBQ call
displays the job queue status on screen, not a report.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SCH506 | SCH506CL | Prompt screen (6-parameter PLIST) | Staged (this module) |
| GETJQ | SCH506CL | Get job queue name | Not found |
| SBMJOB | SCH506CL | Submit SCH_GL_INT (scheduled or immediate) | IBM i command |
| MSGJOBQ | SCH506CL | Show job queue status for SCH_GL_INT | Available (CTLSRC) |
| SCH506JQ | SCH506CL (via SBMJOB) | Batch companion: char-to-dec, calls SCH507 | Staged (this module) |
| SCH500 | SCH506 (Cmd 03) | Maintain Txn Waves (S521) | Available (staged -- module S521) |
| SCH501 | SCH506 (Cmd 05) | Txn Waves Search | Not found |
| SCH507 | SCH506JQ | Posting engine: creates gljent member per wave | Not found |
| DATGET | SCH506 (start-up) | Raw system date (*DATE) | Available (_SUBPROGRAMS) |
| DATCHG | SCH506 (start-up, validation) | Date format conversion (SYS to YMD, with century) | Available (_SUBPROGRAMS) |
| DATE10 | SCH506 (start-up) | System date with century (header) | Available (CTLSRC) |
| DAT505 | SCH506 (validation) | Split date into century + 6-digit date | Available (_SUBPROGRAMS) |
| IDATE | SCH506 (validation) | Calendar date validity check | Available (_SUBPROGRAMS) |
| DAT506 | SCH506 (validation) | Year-range check with its own error message | Available (_SUBPROGRAMS) |

### 16.2 Display Files

| File | Formats | Notes |
|---|---|---|
| SCH506FM | SCRN1 | Workstation; staged |

## 17. Error Handling

Eight compile-time error messages (ERR array, 8 x 60 chars), displayed on the 60-char
error line (row 20) together with field-level highlights (indicators 21 wave, 22 from,
23 to, 24 run-at date, 25 run-at time; 22+23 together on from-vs-to errors). The DAT506
year-range check shows its own 34-character message text in place of the ERR array text
when it fails.

| No. | Message (verbatim) |
|---|---|
| 01 | Invalid Wave entered. |
| 02 | Invalid Date entered. |
| 03 | 'From Date' cannot be after 'To Date'. |
| 04 | 'From Date' and 'To Date' must be in the same MONTH/YEAR. |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |

## 18. Security

- No auth program call in the staged entry point: SCH506CL contains no SGM580 / GETUSR
  call and SCH506 calls none; access is enforced by the calling menu and IBM i object
  authority.
- The batch job runs under the submitting user's authority (SBMJOB with the job queue
  returned by GETJQ).
- No record locking: no staged program of this module updates a record.
- No confirmation on accept: Cmd 07 submits the batch job immediately once validation
  passes.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu] --> C[SCH506CL]
    C --> S[SCH506 prompt screen]
    S --> A[SCH500 maintain txn waves - staged S521]
    S --> B[SCH501 wave search - not staged]
    S --> D[DATGET / DATCHG / DATE10 dates]
    S --> E[DAT505 / IDATE / DAT506 date validation]
    C --> G[GETJQ job queue - not staged]
    C --> J[SBMJOB SCH_GL_INT]
    J --> Q[SCH506JQ batch companion - staged]
    Q --> P[SCH507 posting engine - not staged]
    C --> V[MSGJOBQ job status]
```

| Level | Program | Caller |
|---|---|---|
| 0 | Calling menu | -- |
| 1 | SCH506CL | menu |
| 2 | SCH506, GETJQ, MSGJOBQ | SCH506CL |
| 2 | SCH500, SCH501, DATGET, DATCHG, DATE10, DAT505, IDATE, DAT506 | SCH506 |
| 3 | SCH506JQ | SBMJOB (job) |
| 4 | SCH507 | SCH506JQ |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    C[SCH506CL controller] --> S[SCH506 program]
    S --> F1[SCH506FM display file]
    S --> F2[SCHGLI - wave type chain]
    S --> F3[SCHGLIL1 - wave existence check]
    S --> F4[MENUCTL - header]
    S --> U1[DATGET / DATCHG / DATE10 - dates]
    S --> U2[DAT505 / IDATE / DAT506 - date validation]
    S --> U3[SCH500 - maintain waves]
    S --> U4[SCH501 - wave search]
    C --> U5[GETJQ - job queue]
    C --> U6[SBMJOB - submit SCH_GL_INT]
    C --> U7[MSGJOBQ - job status]
    U6 --> JQ[SCH506JQ batch companion]
    JQ --> P[SCH507 posting engine]
```

## 21. Logical Architecture

CL controller (SCH506CL) + single-screen OPM RPG prompt (SCH506) + batch companion
(SCH506JQ). The interactive half performs all validation (wave existence, calendar /
year / range / month-year date checks, run-at date/time checks) over two read-only keyed
files (SCHGLI / SCHGLIL1, MENUCTL); the data-producing half is a submitted batch job
(SCH_GL_INT) that chains into the un-staged posting engine SCH507. Shared date utilities
(DATGET / DATCHG / DATE10 / DAT505 / IDATE / DAT506) support every date rule. No database
constraints -- all integrity is application-level (wave existence, date rules) and the
module itself writes nothing.

## 22. Diagram Index

| Figure | Type | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 (also BR wiki section 5) |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.4 |

## 23. Technical Observations

### 23.1 Code Complexity

Low to moderate: a single screen, 14 business rules, and a linear validation cascade of
date checks. The complexity of the module lives in the un-staged SCH507, not in the
staged programs.

### 23.2 Notable Patterns

- CLP + prompt + JQ trio: the interactive program returns values in a PLIST; the CLP
  submits the batch job; the JQ program re-converts the character job parameters to
  decimal (job parameters must be character).
- Dec-to-char conversion in the CLP and char-to-dec conversion in the JQ mirror each
  other exactly.
- The run-at date parameter (XRUNDT) is initialised from the raw QDATE at start-up and
  is only refreshed from the user's display field (XXRUND) via DAT505 when the run-at
  validation actually runs -- the skip path therefore returns the initial value, which
  is harmless because the CLP requires both date and time to be non-zero to schedule.
- Command keys: KA = Cmd 01; KC = Cmd 03; KE = Cmd 05; KG = Cmd 07 (accept); NKG used
  for the re-display exit.
- Fixed job name SCH_GL_INT (no user choice); job queue resolved at run time via GETJQ.

### 23.3 Missing Documentation

- SCH507 (posting engine): not staged -- the gljent journal file, member naming pattern,
  journal layout, and the transaction selection inside a wave/date range are "Unable to
  determine from source code."
- SCH501 (wave search) and GETJQ (job queue lookup): not staged -- only their
  call/return parameters are known.
- SCHGLI / SCHGLIL1 physical definitions not staged; layouts inferred from usage.

### 23.4 Commented-out / removed code

- None found in the staged SCH506.RPG (no column-7 '-' lines; the only '*' lines are the
  standard comment banners).
- CLP and JQ headers: created 23 October 2001 by Chua Ee Shan (RPG header 22 October
  2001); DSPF timestamp 20011023 CHUAES -- no later amendments visible.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Availability |
|---|---|
| SCHGLI | Read; physical definition Not found |
| SCHGLIL1 | Read (alias of SCHGLI); physical definition Not found |
| MENUCTL | Available (CTLSRC) -- read |

### A.2 Programs

| Program | Availability |
|---|---|
| SCH500 | Available (staged -- module S521) |
| SCH501 | Not found |
| SCH507 | Not found |
| GETJQ | Not found |
| MSGJOBQ | Available (CTLSRC) |
| DATGET | Available (_SUBPROGRAMS) |
| DATCHG | Available (_SUBPROGRAMS) |
| DATE10 | Available (CTLSRC) |
| DAT505 | Available (_SUBPROGRAMS) |
| IDATE | Available (_SUBPROGRAMS) |
| DAT506 | Available (_SUBPROGRAMS) |
| SCH506JQ | Staged (this module, batch companion) |

### A.3 Display Files

| File | Availability |
|---|---|
| SCH506FM | Available (staged) |

### A.4 Printer Files

None staged.

### A.5 Summary

14 callee programs (3 staged in this batch: SCH500, SCH506JQ, and the module's own
SCH506), 3 database files (none updatable), 1 display file. Three programs (SCH501,
SCH507, GETJQ) are Not found and are listed under Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SCH506.RPG | 327 | 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506.RPG |
| SCH506CL.CLP | 56 | 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506CL.CLP |
| SCH506JQ.CLP | 26 | 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506JQ.CLP |
| SCH506FM.DSPF | 96 | 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\SCH506FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View functional specification from staged sources (S523, batch S521-S525) |

## Appendix D: Program Call Matrix

### SCH506CL.CLP

| CALL / command | Purpose | Where staged |
|---|---|---|
| SCH506 | Prompt screen (6-parameter PLIST) | Staged (this module) |
| GETJQ | Job queue name | Not found |
| SBMJOB | Submit SCH_GL_INT (scheduled or immediate) | IBM i command |
| SCH506JQ | Batch companion (via SBMJOB) | Staged (this module) |
| MSGJOBQ | Job queue status display | CTLSRC (available) |

### SCH506.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATGET | Raw system date (start-up) | _SUBPROGRAMS (available) |
| DATCHG | Date conversion SYS to YMD (start-up, validation) | _SUBPROGRAMS (available) |
| DATE10 | Header system date | CTLSRC (available) |
| SCH500 | Cmd 03 maintain txn waves | Staged (module S521) |
| SCH501 | Cmd 05 wave search | Not found |
| DAT505 | Date split (from / to / run-at) | _SUBPROGRAMS (available) |
| IDATE | Calendar validity (from / to / run-at) | _SUBPROGRAMS (available) |
| DAT506 | Year range (from / to / run-at) | _SUBPROGRAMS (available) |

### SCH506JQ.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SCH507 | Posting engine (gljent member per wave) | Not found |

---
## Provenance

Module S523 documentation generated fresh from the staged sources in
01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\ (batch S521-S525, agent log
05_OUTPUT\_BUILDLOG_S521_S525.md). A CLP is staged (SCH506CL) but it contains no auth
program call -- the no-auth-gate rule applies (see BR-001 / section 18).
