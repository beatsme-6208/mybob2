# Active Teacher Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Active
Teacher Listing module (STC651) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

**Module type:** Report selection and batch submission. One screen with: Printing
Year/Month (mandatory), Report Title (mandatory, 60 chars), Remark 1 and Remark 2
(optional, 20 chars each), and an optional Run At Date/Time (validated but -- see
BR-009 -- never actually passed to the report job). The controller authenticates the
user (SGM580) and submits the report program STC652JQ as a background job.

**Important:** the staged controller contains a large block of commented-out job
submission code (scheduled path, immediate-with-job-queue path, confirmation message,
direct call) plus ONE active, simpler SBMJOB line. The active line submits to the
default job queue, with no job name, no confirmation message, and without the run
date/time. BR-009 documents the practical consequences.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Active Teacher Listing module lets an authorised School User request a printed
listing of active teachers for a given year/month. The screen collects:

- **Printing Yr/Mth** -- 6-digit YYYYMM, mandatory, real month, in the permitted year
  range. No "not in the future" check exists (see BR-005).
- **Report Title** -- mandatory, up to 60 characters (labelled "Report Title / Text"
  on the screen).
- **Remark 1 / Remark 2** -- optional, up to 20 characters each.
- **Run At Date / Run At Time** -- labelled "Schedule Report". Validated as a complete
  and non-past schedule, BUT the active submission line does not pass them on (BR-009).

On accept (Cmd07), the controller submits STC652JQ as a background job (parameters:
user number, year/month, remark 1, remark 2, title, and a blank 20-char sixth
parameter). No confirmation message is shown on the active path. The user's session
continues immediately.

| Property | Value |
|---|---|
| Module Name | Active Teacher Listing |
| Primary Program | STC651 |
| Controller | STC651CL |
| Screen File | STC651FM (1 record format: SCRN1) |
| Batch report program | STC652JQ (Not found in staged source) |
| Reference files | MENUCTL (screen header); GMBSE (declared, never used, Not found) |
| Business Area | Music School Administration -- Teacher |
| Original write date | 26/08/2004 (TeeCH) |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu
(menu "Active Teacher Listing"). The exact menu option number is not confirmed from the
staged source.

Entry is gated by a School User authentication check in the controller (SGM580, user
group 'SCH', minimum level 1, program name 'STC651'). See Section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher reporting menu area |
| 3 | Select the Active Teacher Listing option |
| 4 | The controller authenticates the user (SGM580, min level 1) and opens the selection screen |
| 5 | The user enters month/title/remarks (and optionally a schedule) and presses Cmd07; the report job is submitted in the background |

---

## 3. User Stories

Short list -- full stories with acceptance criteria are in `STC651-User-Stories.md`.

| ID | Story |
|---|---|
| US-001 | Be authenticated as a School User before the screen opens |
| US-002 | Open the Active Teacher Listing selection screen |
| US-003 | Set the printing month, report title, remarks and an optional schedule |
| US-004 | Submit the active teacher listing as a background batch job |
| US-005 | Return without submitting |

---

## 4. Business Rules

### BR-001: Entry is gated by a School User authentication check

**Rule:** STC651CL retrieves the signed-on user profile (RTVUSRPRF) and calls SGM580
with user group 'SCH', minimum level 1, and the program name 'STC651'. If the returned
cancel code is not 'OK', the controller ends immediately and the selection screen is
never opened.

**Business Impact:**
- Only registered School Users at access level 1 or above can use this module. The
  signed-in user number (INNBR) is later passed to the report job, so the report knows
  who requested it.

Source: STC651CL.CLP lines 39-42.

---

### BR-002: The printing Year/Month is mandatory

**Rule:** The Printing Yr/Mth field cannot be blank (zero) when the selections are
accepted.

**Business Impact:**
- Fail: "Printing Year / Month must not be blank !" is shown and the field is
  write-protected until corrected.

Source: STC651.RPG lines 97-101 (YYMM IFEQ *ZERO -> ERR,1, indicator 21).

---

### BR-003: The printing Year/Month must be a real YYYYMM value

**Rule:** The entered value is converted to a year-month-day candidate (day forced to
01) and tested by the date validity utility SGM525. If it is not a real calendar
month, "Year/Month must be in YYYYMM format." is shown.

Source: STC651.RPG lines 101-124 (build TEMDAT, convert via DAT507, CALL SGM525 ->
ERR,6).

---

### BR-004: The printing Year/Month must be inside the permitted year range

**Rule:** The same candidate date is tested by the date range utility DAT506; on
failure the utility's own message is shown on the error line.

Source: STC651.RPG lines 126-134 (CALL DAT506, error text passed to ERROR).

---

### BR-005: Future printing months are accepted (no "not in future" check exists)

**Rule:** The program computes the current year-month (CURYM, line 80) but never
compares it to the entered month. Unlike STC591/STC626/STC595 (where the check is
explicit, active or disabled), here the check simply does not exist.

**Business Impact:**
- A user can request a listing for a future month; what the report does with
  not-yet-existing data is "Unable to determine from source code" (STC652JQ not
  staged).

Source: STC651.RPG line 80 (CURYM computed, no later use).

---

### BR-006: The Report Title is mandatory

**Rule:** The 60-character Report Title (labelled "Report Title / Text" on the screen)
must not be blank on accept.

**Business Impact:**
- Fail: "Report Title must not be blank !" is shown (indicator 22 drives the reverse
  display and write-protect of the title field).

Source: STC651.RPG lines 137-141 (TL IFEQ *BLANKS -> ERR,7, SETON 22).

---

### BR-007: Remarks 1 and 2 are optional free text

**Rule:** Remark 1 and Remark 2 (20 characters each) may be left blank; when entered
they are passed to the report job (presumably printed on the listing header). No
validation is applied to their content. The DSPF declares reverse/write-protect for
them (indicators 23/24) but the RPG never sets those indicators, so the fields are
always editable.

Source: STC651.RPG (R1/R2 passed via PLIST; no checks); STC651FM.DSPF lines 57-62
(indicators 23/24); STC651CL.CLP lines 62-66, 89-90 (passed to the job).

---

### BR-008: The optional Run At Date/Time must be complete, valid and not in the past

**Rule:** The Run At Date and Run At Time (section "Schedule Report") are either both
blank (valid -- run now) or both entered, with these constraints:
- Time entered without a date -> "Invalid Run at Date entered."
- The date must be a valid calendar date (IDATE) -> otherwise "Invalid Run at Date
  entered."
- The date must fall in the permitted year range (DAT506; utility message).
- The date must not be before the current date -> "Run at Date cannot be before
  Current Date."
- The time must be entered (if a date is) -> otherwise "Run at Time can only be 0 if
  the Run at Date is blank."; it must be 000000-235959 with valid minutes and seconds
  -> otherwise "Invalid Run at Time entered."; if the date is today, the time must be
  later than the current system time.

Source: STC651.RPG lines 145-250 (full sequence; indicators 25/26).

---

### BR-009: DEFECT/quirk -- the accepted schedule and job queue are never used

**Rule:** Despite BR-008, the ACTIVE submission line is:
`SBMJOB CMD(CALL PGM(STC652JQ) PARM(&INNBRC &YYMMC &R1 &R2 &TLC &X1))`
(STC651CL.CLP lines 89-90). It:
- passes NO run date/time (the SCDDATE/SCDTIME scheduled path is commented out,
  lines 73-77) -- the job always runs immediately, whatever the user typed;
- specifies NO JOBQ (the option-8228 queue is resolved at lines 55-60 but never
  referenced by the active line) -- the job goes to the caller's default job queue;
- specifies NO JOB() name -- a generated job name is used;
- shows NO confirmation (the MSGJOBQ call is commented out, line 84);
- appends a sixth, always-blank 20-character parameter (&X1, declared at line 17,
  never assigned).

**Business Impact:**
- The "Schedule Report" fields are a dead feature: users may schedule a run and
  believe it will occur later, but the report runs immediately on acceptance.
- The report appears in the default job queue with an uncontrolled name and no
  user-visible confirmation.
- If the deployed system behaves differently (scheduled runs, confirmation message),
  the live source differs from this staged text; live behaviour in those respects is
  "Unable to determine from source code."

Source: STC651CL.CLP lines 17, 55-60, 73-87 (commented block), 89-90 (active).

---

### BR-010: The listing runs as a background batch job produced by STC652JQ

**Rule:** On accept, the report program STC652JQ is submitted as a background job
receiving, in order: the requesting user number (5 chars), the printing year/month
(6 chars), Remark 1 (20), Remark 2 (20), the Report Title (60), and a blank 20-char
parameter. The report layout itself is produced by STC652JQ and is not part of this
module's staged source.

Source: STC651CL.CLP lines 89-90; STC652JQ Not found.

---

### BR-011: Returning does not submit anything

**Rule:** Cmd01 (Return) sets the key code 'KA'; the controller detects it and ends
without submitting any job. No work files are created, so there is nothing to clean up.

Source: STC651.RPG lines 90-93 (KA -> XCMDKY 'KA'); STC651CL.CLP line 51.

---

### BR-012: Cmd02 "Search Base" is a dead key

**Rule:** The display file defines CF02 and the on-screen label "Cmd 02 = Search Base"
(borrowed from the STC597 template), but the RPG has no Cmd02 handler and the screen
has no base field. Pressing Cmd02 does nothing.

Source: STC651FM.DSPF lines 11, 37; STC651.RPG (no KB block in the loop).

---

### BR-013: File GMBSE is declared but never used

**Rule:** The F-spec declares `*GMBSE` (externally described, keyed) but the program
never chains or reads it, and no GMBSE file definition exists in the staged source.
Its intended purpose (a "base" reference of some kind) is "Unable to determine from
source code."

Source: STC651.RPG line 8 (F-spec); no GMBSE usage in C-specs; file Not found.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Active Teacher Listing] --> B[Controller: SGM580 auth check SCH min level 1]
    B --> C{Auth OK?}
    C -->|No| D[End - screen never opens]
    C -->|Yes| E[Open selection screen SCRN1]
    E --> F{Which key?}
    F -->|Cmd01 Return| G[End - nothing submitted]
    F -->|Cmd07 Accept Print| H{Month, title, schedule valid?}
    H -->|Month blank| I[Error: Printing Year/Month must not be blank]
    H -->|Month not YYYYMM| J[Error: Year/Month must be in YYYYMM format]
    H -->|Year out of range| K[Error from date range utility]
    H -->|Title blank| L[Error: Report Title must not be blank]
    H -->|Schedule invalid| M[Error on run at date/time]
    I --> E
    J --> E
    K --> E
    L --> E
    M --> E
    H -->|Yes| N[Submit STC652JQ background job immediately]
    N --> O[No confirmation shown; no job queue named]
    O --> P[End; user session continues]
```

Note: the "Schedule Report" fields influence validation only; the job is always
submitted immediately (BR-009).

---

## 6. Validation Rules

| ID | Field / Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|
| V-001 | User (entry) | Registered School User, group 'SCH', min level 1 | Controller ends silently; screen never opens |
| V-002 | Printing Yr/Mth (Cmd07) | Not blank | "Printing Year / Month must not be blank !" |
| V-003 | Printing Yr/Mth (Cmd07) | Real calendar month | "Year/Month must be in YYYYMM format." |
| V-004 | Printing Yr/Mth (Cmd07) | Permitted year range | Message from the date range utility |
| V-005 | Printing Yr/Mth (Cmd07) | Future months allowed (no check exists) | -- (no error; BR-005) |
| V-006 | Report Title (Cmd07) | Not blank | "Report Title must not be blank !" |
| V-007 | Run at date (Cmd07, when time entered) | Date must be present | "Invalid Run at Date entered." |
| V-008 | Run at date (Cmd07, entered) | Valid calendar date; permitted year range | "Invalid Run at Date entered." / utility message |
| V-009 | Run at date (Cmd07, entered) | Not before the current date | "Run at Date cannot be before Current Date." |
| V-010 | Run at time (Cmd07, date entered) | Must be entered; 000000-235959 with valid minutes/seconds; if today, later than now | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

Business names are used below; the physical file name is shown in parentheses.

### System Control (MENUCTL)

**Purpose:** Screen header data. Read once at program start (opened, chained at
control number 1, closed); never updated.

### GMBSE (Base Reference -- declared, unused)

**Purpose:** Declared on the F-spec but never accessed; no staged definition exists.
Contents and purpose "Unable to determine from source code."

No work files are created by this module; all selections travel as job parameters.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called By | Purpose | Availability |
|---|---|---|---|
| SGM580 | STC651CL | School User authority check ('SCH', min level 1) | Available |
| MENU16 | STC651CL | Read system option 8228 (result unused by the active submission line) | Available (CTLSRC) |
| STC652JQ | STC651CL (batch) | The actual active teacher listing report | Not found |
| MSGJOBQ | STC651CL | Confirmation message (COMMENTED OUT -- not called on the active path) | Available (CTLSRC) |
| DATE10 | STC651 | System date with century (called twice) | Available (CTLSRC) |
| DATGET | STC651 | System date (6-digit) | Available (CTLSRC) |
| DATCHG | STC651 | Date format/century conversion (SYS to YMD) | Available (CTLSRC) |
| DAT505 | STC651 | Run-date century handling | Available (CTLSRC) |
| IDATE | STC651 | Calendar date validity test | Available (CTLSRC) |
| DAT506 | STC651 | Permitted year-range check (month and run date) | Available (CTLSRC) |
| SGM525 | STC651 | Date validity test (printing month) | Available |
| DAT507 | STC651 | Date format conversion (DMY/YMD) | Available (CTLSRC) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read (chain 1) | Screen header text |
| GMBSE | Declared, never accessed | Not found in staged source; purpose undetermined |

No work files are created or written by this module.

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called by STC651CL: user group 'SCH', minimum level 1, program name 'STC651'. Failure ends the controller before the screen opens |
| Access level | 1 (MINLVL declared as 1 in the CLP) |
| User identity in report | The authenticated user number (INNBR) is passed as the first parameter to STC652JQ |
| Data isolation | Not applicable -- no per-user work files |
| Sensitive data | The listing is produced by STC652JQ; its own security "Unable to determine from source code" |
| Job placement risk | The active SBMJOB names no job queue (BR-009); the report runs on whatever default queue the submitting job uses |

---

## 10. Error Messages

All messages are stored in a compile-time error array (15 positions, 60 characters
each). Positions 8-15 are unused.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Printing Year / Month must not be blank !" | Printing Yr/Mth zero on accept |
| ERR,2 | "Invalid Run at Date entered." | Run date missing (time entered), or fails calendar validation |
| ERR,3 | "Run at Date cannot be before Current Date." | Run date earlier than today |
| ERR,4 | "Run at Time can only be 0 if the Run at Date is blank." | Date entered but time zero |
| ERR,5 | "Invalid Run at Time entered." | Time out of range, invalid minutes/seconds, or earlier than now when the date is today |
| ERR,6 | "Year/Month must be in YYYYMM format." | Printing month not a real calendar month |
| ERR,7 | "Report Title must not be blank !" | Report Title blank on accept |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Dead scheduling feature | Run At Date/Time are validated but never passed to the job; a "scheduled" report actually runs immediately. Users may be misled. | BR-008, BR-009 |
| No confirmation, uncontrolled job | The active submission shows no message, names no job and uses no job queue; the report can be hard to find or trace. | BR-009 |
| Future months accepted | No "not in future" check exists; a future-month request is accepted and its result is undetermined. | BR-005 |
| Report program not in staging | STC652JQ is not staged; its layout, data sources and printer are "Unable to determine from source code." The extra 6th parameter's meaning is likewise undetermined. | BR-010 |
| Dead key and dead file | Cmd02 "Search Base" does nothing; the GMBSE file is declared but never used. Both are template leftovers that confuse maintenance. | BR-012, BR-013 |
| Silent auth failure | A failed SGM580 check simply ends the controller. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Either wire the schedule through or remove it.** Pass SCDDATE/SCDTIME on the
   active SBMJOB (the commented code shows exactly how), or drop the fields to avoid
   misleading users.
2. **Restore the job queue and job name.** Re-enable JOBQ(&JOBQ) (option 8228) and
   JOB(STC652JQ) so reports are traceable, and restore the MSGJOBQ confirmation.
3. **Decide the future-month policy.** Add or explicitly remove the month check and
   document it (sibling modules are inconsistent here).
4. **Remove the dead key (Cmd02) and the unused GMBSE F-spec.**
5. **Clarify the 6th job parameter** (&X1) in the report program's interface.
6. **Surface a preview** (e.g., number of active teachers for the month) before
   submitting.
7. **Use native date handling** instead of the shared date utilities.

---

*End of STC651 Business Rules Wiki (Business View v2.0)*
*Business rules traced to local source: STC651.RPG, STC651CL.CLP, STC651FM.DSPF*
*Document standard: Business View v2 | December 2026*
