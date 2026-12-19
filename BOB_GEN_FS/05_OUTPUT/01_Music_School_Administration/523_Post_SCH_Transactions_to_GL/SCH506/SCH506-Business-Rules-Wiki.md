# Post SCH Transactions to G/L
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Post SCH Transactions to G/L**
module (SCH506CL / SCH506 / SCH506FM, plus the batch companion SCH506JQ), module S523. It
is written for business users, auditors and analysts. All statements are traceable to the
staged source files listed in section 8.

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

Post SCH Transactions to G/L is the trigger for posting school transactions to the
general ledger. The user selects a G/L batch wave (blank = all waves), a transaction
date range (from / to, same month and year), and optionally a future "run at" date and
time. On acceptance the module submits a batch job named SCH_GL_INT; the batch job runs
the companion program SCH506JQ, which in turn calls SCH507 to create the G/L interface
("gljent") journal members for the selected waves and date range. The user can also open
the companion maintenance modules directly from the prompt screen: Cmd 03 maintains the
transaction waves (S521, SCH500) and Cmd 05 searches for a wave (SCH501).

The prompt screen performs all user-facing validation; the heavy posting work happens in
the background job. The posting engine itself (SCH507) is not staged, so the journal
content it produces is "Unable to determine from source code."

Source: SCH506.RPG header (post school transactions to g/l, 22 Oct 2001, Chua Ee Shan);
SCH506CL.CLP header; SCH506JQ.CLP lines 22-24.

## 2. How to Access This Module

- From the calling school administration menu, via the CL controller SCH506CL. The CLP
  makes no auth program call (no SGM580 or GETUSR); access is enforced by the calling
  menu and IBM i object authority (see section 9).
- The CLP opens the prompt screen SCH506FM SCRN1 ("SCH506 -- Post School Transactions to
  G/L") with: Wave (2 digits, "(Blank = All)"), Transaction Date Range From / To
  (dd/mm/yyyy), Run at Date (dd/mm/yyyy) and Run at Time (hh:mm:ss), plus "Cmd 01 =
  Return", "Cmd 03 = Maintain Txn Waves", "Cmd 05 = Txn Waves Search", "Cmd 07 = Accept".

Source: SCH506CL.CLP lines 26-28; SCH506FM.DSPF lines 8-96.

## 3. User Stories

- US-001: Be limited by menu and object authority (no in-program auth gate)
- US-002: Set up a posting run (wave + date range)
- US-003: Schedule the posting for a future date and time
- US-004: Maintain or search transaction waves from the prompt screen
- US-005: Leave the module without submitting

See `SCH506-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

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
Each date is checked for validity (IDATE) and for an acceptable year range (DAT506). An
invalid from date raises error 02 "Invalid Date entered." on the From field (or the
DAT506 year-range message); the to date is checked the same way on the To field.
Source: SCH506.RPG lines 94-150.

### BR-004: The from date cannot be after the to date
Both dates are converted to storage format (year-month-day with century) and compared;
from after to raises error 03 "'From Date' cannot be after 'To Date'." on both date
fields.
Source: SCH506.RPG lines 152-190; ERR line 322.

### BR-005: The from and to dates must fall in the same month and year
The year-month part of each date is compared; a mismatch raises error 04 "'From Date' and
'To Date' must be in the same MONTH/YEAR." on both date fields. A posting run therefore
always covers a slice of one calendar month.
Source: SCH506.RPG lines 192-202; ERR line 323.

### BR-006: The run-at date and time are optional together
If both the Run at Date and Run at Time are blank/zero, the run-at validation is skipped
entirely and the batch job is submitted immediately (unscheduled).
Source: SCH506.RPG lines 204-209; SCH506CL.CLP lines 43-52 (immediate SBMJOB branch).

### BR-007: A run-at date, when entered, must be valid and not in the past
A zero run-at date raises error 05 "Invalid Run at Date entered." (this can only occur if
the time is entered without the date, since a blank pair skips validation); an invalid
calendar date or year range raises the same error 05 (or the DAT506 year-range message).
A run-at date before the current date raises error 06 "Run at Date cannot be before
Current Date."
Source: SCH506.RPG lines 213-271; ERR lines 324-325.

### BR-008: A run-at time is required when a run-at date is entered
If a run-at date is present the time must be non-zero (error 07 "Run at Time can only be
0 if the Run at Date is blank."); it must be within 00:00:00 to 23:59:59 (error 08
"Invalid Run at Time entered."); and if the run-at date is today, the time must not be in
the past (error 08).
Source: SCH506.RPG lines 273-310; ERR lines 326-327.

### BR-009: Accept submits a batch job named SCH_GL_INT
On Cmd 07 the RPG program returns to the CLP (cancel code not 'CANCEL'); the CLP obtains
a job queue name (GETJQ) and submits the job: CMD(CALL PGM(SCH506JQ) PARM(wave, from, to))
with job name SCH_GL_INT. If a run-at date and time were entered, the job is scheduled on
that date/time (SCDDATE/SCDTIME); otherwise it is submitted immediately. Finally the CLP
displays the job queue status via MSGJOBQ for job SCH_GL_INT.
Source: SCH506CL.CLP lines 30-54; SCH506.RPG lines 312-316.

Note on Enter vs Cmd 07: every Enter runs the full validation cascade. At the end of the
cascade, if Cmd 07 was NOT pressed (NKG), control goes back to the screen; only a valid
Cmd 07 falls through to the END tag, which sets LR so the PLIST values (wave, from/to
dates, cancel code, run-at date/time) return to the CLP and the job is submitted there.

### BR-010: The batch job chains SCH506JQ into SCH507
The scheduled/immediate job runs SCH506JQ, which converts the character parameters back
to numeric and calls SCH507 with wave, from date and to date. Per the SCH506JQ comment,
SCH507 "create[s] a gljent member for each wave". SCH507 is not staged; the journal
member name pattern and content are "Unable to determine from source code."
Source: SCH506JQ.CLP lines 18-24.

### BR-011: Cmd 03 opens the transaction wave maintenance module
Cmd 03 on the prompt screen calls SCH500 (Maint School Transaction Code, S521) with no
parameters; the user can create/edit/delete wave definitions and returns here on exit.
Source: SCH506.RPG lines 65-67.

### BR-012: Cmd 05 opens the wave search
Cmd 05 calls SCH501 (transaction wave search); a non-zero return is chained against
SCHGLI and fills the Wave field (with its existence check). SCH501 is not staged.
Source: SCH506.RPG lines 69-81.

### BR-013: Cmd 01 returns without submitting anything
Cmd 01 sets the cancel code to 'CANCEL' and ends the RPG program; the CLP sees 'CANCEL'
and ends without submitting any job. No job is created and no message is shown.
Source: SCH506.RPG lines 58-63; SCH506CL.CLP lines 30-32.

### BR-014: The run-at date defaults to today with a zero time
At start-up the wave and both transaction dates are zeroed, but the run-at date is
pre-filled with the current system date and the run-at time with zero. Because the
skip-validation rule (BR-006) only applies when BOTH fields are zero, the pre-filled
date means the run-at validation always runs: pressing Accept with everything at its
default fails with error 07 ("Run at Time can only be 0 if the Run at Date is blank.")
unless the user either clears the run-at date (both fields then zero -> submit
immediately) or enters a valid future time. The header date is the system date (DATE10).
Source: SCH506.RPG lines 44-51 (initialisation), 204-209 (skip rule), 273-279 (error
07); SCH506FM.DSPF lines 74, 85-94.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SCH506CL] --> B[CLP calls prompt screen SCH506]
    B --> C[Load menu header, system date, defaults: wave 0, dates blank, run-at = today 0]
    C --> D{Command key}
    D -- Cmd01 --> E[Cancel code CANCEL, CLP ends, no job]
    D -- Cmd03 --> F[Maintain Txn Waves via SCH500 - S521]
    F --> D
    D -- Cmd05 --> G[Wave search SCH501 fills wave field]
    G --> D
    D -- Enter or Cmd07 --> H[Validate wave, from/to dates, run-at date and time on every Enter]
    H -- wave not found --> I[Error 01]
    H -- bad date --> J[Error 02 or year range message]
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

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Wave | Optional (blank = all); if non-zero must exist in the school transaction wave file | 01 |
| From Date | Valid calendar date; acceptable year range | 02 / year-range msg |
| To Date | Valid calendar date; acceptable year range | 02 / year-range msg |
| From vs To | From must not be after To | 03 |
| From/To month-year | Both dates must be in the same month and year | 04 |
| Run at Date | Optional with Run at Time (both blank = run now); if entered: non-zero, valid date, not before today | 05 / 06 |
| Run at Time | Required if Run at Date entered; within 00:00:00-23:59:59; not in the past when the date is today | 07 / 08 |

## 7. Data Entities

- **School Transaction Wave definition** (SCHGLI, viewed as SCHGLIL1) -- the wave
  definitions maintained by S521; read here for wave existence checks and wave search.
- **G/L journal interface member ("gljent")** -- created by SCH507 in the batch job; the
  physical file and layout are not referenced by the staged programs: "Unable to
  determine from source code."
- **Menu Control** (MENUCTL) -- screen header text. Read-only here.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SCH500 | Maintain Txn Waves (Cmd 03) | Available (staged -- module S521) |
| SCH501 | Txn Waves Search (Cmd 05) | Not found |
| DATGET | Retrieve system date with century (CLP-style date) | Available (_SUBPROGRAMS) |
| DATCHG | Date format conversion (SYS to YMD, with century) | Available (_SUBPROGRAMS) |
| DATE10 | System date with century (header date) | Available (CTLSRC) |
| DAT505 | Split date into century + 6-digit date | Available (_SUBPROGRAMS) |
| IDATE | Calendar date validity check | Available (_SUBPROGRAMS) |
| DAT506 | Year-range check with its own error message | Available (_SUBPROGRAMS) |
| GETJQ | Get job queue name (CLP) | Not found |
| MSGJOBQ | Show job queue status (CLP) | Available (CTLSRC) |
| SCH506JQ | Batch companion (staged) -- calls SCH507 | Staged (companion) |
| SCH507 | Posting engine: creates gljent member per wave (batch) | Not found |

### Database Files Used

| File | Access |
|---|---|
| SCHGLI | Read (keyed wave existence check) |
| SCHGLIL1 | Read (keyed, alias view of SCHGLI) |
| MENUCTL | Read (screen header) |

No file is written by any staged program of this module; all writes are performed by the
un-staged SCH507 in the batch job.

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in source: SCH506CL contains no auth program call and SCH506 calls none; access is enforced by the calling menu and IBM i object authority |
| Job submission | The batch job runs under the submitting user's authority (SBMJOB with the job queue returned by GETJQ) |
| Record locking | Not applicable -- no staged program updates a record |
| No confirmation on accept | Cmd 07 submits the batch job immediately once validation passes |

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 8 elements, 60 characters each).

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

The year-range check (DAT506) shows its own 34-character message text in place of the ERR
array text when it fails.

## 11. Known Gaps and Business Risks

- **SCH507 (the posting engine) is not staged** -- the actual creation of the G/L
  journal ("gljent") members, the member naming pattern, the journal layout and the
  transaction selection inside a wave/date range are "Unable to determine from source
  code."
- **SCH501 (wave search) and GETJQ (job queue lookup) are not staged** -- only their
  call/return parameters are known.
- **No auth gate in the staged entry point** -- only the calling menu and object
  authority protect the submission of a posting run.
- **No confirmation on accept** -- Cmd 07 immediately submits the batch job; there is no
  "are you sure" step and no summary of how many waves/dates will be processed.
- **The run-at fields default to today / zero** -- a user who only changes the wave and
  dates and presses Accept will be rejected with error 07 unless they clear the run-at
  date or enter a future time (see BR-014).

## 12. Considerations for Modernisation

- Add an accept confirmation showing the waves and date range to be processed.
- Default the run-at date/time to truly "run now" (both blank) so the common path needs
  no extra input.
- Add a progress / result report from SCH507 back to the requester (currently only the
  job queue status is shown).
- Document SCH507 before migration: it is the heart of the module and is not staged.
- Replace the shared date utilities (DATGET / DATCHG / DATE10 / DAT505 / IDATE / DAT506)
  with native date handling.

---
*End of SCH506 Business Rules Wiki (Business View v2.0)*
*Document generated from staged sources: 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\ (SCH506.RPG, SCH506CL.CLP, SCH506JQ.CLP, SCH506FM.DSPF)*
*Document standard: Business View v2 | December 2026*
