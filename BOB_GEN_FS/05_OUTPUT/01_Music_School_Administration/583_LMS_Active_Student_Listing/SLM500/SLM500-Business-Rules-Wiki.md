# LMS Active Student Listing
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the LMS Active
Student Listing module (SLM500) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

**DDS screen reference:** SCRN1 (selection) -- confirmed from staged read of SLM500FM.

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

The LMS Active Student Listing module lets an authorised school user request a listing of
LMS active students (or active users) for a given year/month. The interactive screen
collects the selection criteria -- year/month, whether the data should be emailed in Excel
format, and an optional deferred run-at date and time -- validates them, and then the CL
controller submits the actual report job (SLM501JQ) as a background job to the print job
queue chosen by a system option. The user is not kept waiting: the module immediately
shows the standard background-job message screen and returns to the menu.

The report job itself (SLM501JQ) is not part of the staged source for this module; its
exact selection and report layout are therefore documented only as far as the CL
controller's call proves (it receives the year/month as a 6-character value and the Excel
Y/N flag).

| Property | Value |
|---|---|
| Module Name | LMS Active Student Listing |
| Module S No | S583 |
| Primary Program | SLM500 |
| Controller | SLM500CL |
| Screen File | SLM500FM |
| DDS Record Formats | SCRN1 (selection) |
| Primary Database File | None written or read by the staged SLM500 source except MENUCTL (screen header) |
| Batch Program | SLM501JQ (not staged -- report logic not provable) |
| Business Area | Music School Administration -- LMS |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu as "LMS Active Student
Listing". The exact menu option number was not confirmed from source code. The CL
controller (SLM500CL) performs a School User authentication check before the screen is
shown.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu area |
| 3 | Select the LMS Active Student Listing option |
| 4 | The controller silently checks your School User registration and access level |
| 5 | If authorised, the selection screen (SCRN1) opens with the current year/month pre-filled |

---

## 3. User Stories

Full stories are in `SLM500-User-Stories.md`. Summary:

- US-001: Secure access to the module
- US-002: Request the LMS Active Student Listing for a year/month
- US-003: Choose to receive the listing as an emailed Excel file
- US-004: Defer the report run to a future date and time
- US-005: Receive immediate confirmation that the background job was submitted

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SLM500CL) retrieves the IBM i user profile and calls SGM580
with user group 'SCH', minimum access level 1, and program name 'SLM500'. If the check
returns a cancel code other than 'OK', the controller ends without showing any screen.

**Business Impact:**
- Pass: the selection screen (SCRN1) opens.
- Fail: the program exits silently. No error message is shown. The user returns to the calling menu.

Source: SLM500CL.CLP lines 38-42 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL ... &PRGNM='SLM500'); IF &CANCOD *NE 'OK' GOTO END).

---

### BR-002: Minimum Access Level 1

**Rule:** The minimum access level required to use this module is 1, fixed in the CL
controller.

Source: SLM500CL.CLP line 25 (DCL &MINLVL VALUE(1)).

---

### BR-003: Year/Month Defaults to the Current Month

**Rule:** When the selection screen opens, the Year/Month field is pre-filled with the
current year and month in YYYYMM format, so the user can accept the listing for "now"
without typing anything.

Source: SLM500.RPG lines 74-76 (current YYYYMMDD divided by 100 to derive the current YYYYMM); SLM500FM.DSPF lines 36-44 (XREPYM field).

---

### BR-004: Year/Month Is Mandatory and Must Be a Valid Month-First Date Basis

**Rule:** The Year/Month field must not be blank (or zero) and must represent a real
year/month: the system treats the entered YYYYMM as the first day of that month and
validates it as a calendar date, and also checks the year against the system-maintained
valid year range.

**Detail:** Failure of the date-format check shows the message "Year/Month must be in
YYYYMM format." Failure of the year-range check shows the error text returned by the year
range utility.

Source: SLM500.RPG lines 91-128 (zero check; build YYYYMM + '01' as a date; SGM525 calendar check; DAT506 year range check).

---

### BR-005: Excel Email Flag Must Be Y or N

**Rule:** The "To receive data in EXCEL format by email" flag must be answered Y or N. Any
other answer (including blank) is rejected with the message "Please reply 'Y' or 'N' for
download to excel file."

Source: SLM500.RPG lines 133-138; SLM500.RPG line 267 (ERR,7); SLM500FM.DSPF lines 46-52.

---

### BR-006: Run-at Date and Time Are Optional, but Must Be Supplied Together

**Rule:** The Run at Date and Run at Time fields are optional. If both are blank (zero),
the report runs immediately. If either is supplied, both are required: a blank Run at
Date with a time set (or vice versa) is rejected ("Invalid Run at Date entered." / "Run
at Time can only be 0 if the Run at Date is blank.").

Source: SLM500.RPG lines 142-145 (both zero = skip validation), 149-151 (date must not be zero), 211-215 (time must not be zero when date is set); SLM500.RPG lines 262-264 (ERR,2 / ERR,4).

---

### BR-007: Run-at Date Must Be a Valid Calendar Date Within the Valid Year Range

**Rule:** When a Run at Date is supplied it must be a real calendar date in dd/mm/yyyy
format and its year must fall inside the system-maintained valid year range.

**Detail:** An invalid calendar date is rejected with "Invalid Run at Date entered."; an
out-of-range year is rejected with the error text returned by the year range utility.

Source: SLM500.RPG lines 155-183 (DAT505 conversion; IDATE calendar validity; DAT506 year range).

---

### BR-008: Run-at Date Cannot Be in the Past

**Rule:** The Run at Date cannot be before the current system date. An earlier date is
rejected with "Run at Date cannot be before Current Date."

Source: SLM500.RPG lines 194-207 (compare century and date parts of the run date with the system date).

---

### BR-009: Run-at Time Must Be a Valid Time, and Not in the Past on the Current Day

**Rule:** The Run at Time must be between 00:00:01 and 23:59:59 with minutes and seconds
each at most 59. If the Run at Date is the current date, the time must also be later than
the current system time. Any violation is rejected with "Invalid Run at Time entered."

Source: SLM500.RPG lines 217-246 (bounds checks; minutes and seconds <= 59; same-day time must not be before the current time).

---

### BR-010: The Report Runs as a Background Job on a Configured Job Queue

**Rule:** On a successful accept (Cmd07), the CL controller looks up system option 8228
(via the menu option utility) to obtain the job queue name, and submits the report program
SLM501JQ to that job queue as a background job. The user's session is never blocked by the
report run.

**Detail:** The job receives the Year/Month as a 6-character value and the Excel Y/N flag.
When a Run at Date/Time was validated, the job is submitted as a deferred job with those
values as the schedule date and time; otherwise it runs as soon as the queue processes it.

Source: SLM500CL.CLP lines 57-76 (CHGVAR &CTLQS 8228; CALL MENU16; SBMJOB CMD(CALL PGM(SLM501JQ) PARM(&RYMC &YNC)) JOBQ(&RUNQ) with optional SCDDATE/SCDTIME).

---

### BR-011: Job Queue Name Comes From System Option 8228

**Rule:** The destination job queue for the report is not hard-coded; it is read at run
time from system option number 8228 through the shared menu option lookup utility.

Source: SLM500CL.CLP lines 57-61 (option 8228 resolved to &RUNQ via MENU16).

---

### BR-012: Immediate Job Confirmation Is Shown After Submission

**Rule:** After the report job is submitted, the controller displays the standard
background-job message screen for the submitted job (job reference 'LMS_ActLst') before
returning to the menu.

Source: SLM500CL.CLP lines 70-76 (CALL MSGJOBQ 'LMS_ActLst').

---

### BR-013: Cmd01 Ends Without Submitting Anything

**Rule:** Pressing Cmd01 (Return) on the selection screen ends the module immediately. No
report job is submitted and no message is shown.

Source: SLM500.RPG lines 83-87 (KA indicator returns command key 'KA' to the controller); SLM500CL.CLP lines 50-52 (controller exits on 'KA').

---

### BR-014: Validation Errors Return to the Same Screen

**Rule:** Every validation failure leaves the user on the same selection screen with the
error message displayed in the error line, so the user can correct the field and try
again without re-entering the other criteria.

Source: SLM500.RPG (each failing branch sets the error text, sets the message indicator, and GOTO START to re-display SCRN1); SLM500FM.DSPF line 27 (ERROR field on row 20).

---

## 5. Process Flow

1. The user selects LMS Active Student Listing from the menu.
2. SLM500CL retrieves the IBM i user profile and calls SGM580 (school user group, minimum
   level 1, program 'SLM500'). If the check fails, the module ends silently.
3. SLM500CL calls SLM500, which chains MENUCTL for the header text, retrieves the system
   date, and pre-fills the Year/Month field with the current YYYYMM.
4. The selection screen (SCRN1) shows: Year/Month, the Excel email flag (Y/N), Run at
   Date, Run at Time.
5. The user can:
   - Cmd01: end the module without submitting anything.
   - Cmd07: accept and print. The module validates:
     a. Year/Month not blank and a valid year/month.
     b. Excel flag is Y or N.
     c. Run at Date/Time: both blank, or both supplied; a valid future-or-today date
        within the valid year range; a valid time not in the past on the current day.
     - Any failure shows the corresponding error message and returns to the screen.
6. On success, SLM500 returns command key 'KG' to the controller.
7. SLM500CL resolves the job queue from system option 8228, submits SLM501JQ with the
   Year/Month and Excel flag (deferred if a run-at date/time was given), shows the
   background job message screen for job reference 'LMS_ActLst', and returns to the menu.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[Menu option LMS Active Student Listing selected] --> B[SLM500CL retrieves IBM i user profile]
  B --> C[SGM580 school user authority check, minimum level 1, program SLM500]
  C --> D{Check passed}
  D -- No --> E[Exit silently to calling menu]
  D -- Yes --> F[SCRN1 selection screen, Year/Month pre-filled with current YYYYMM]
  F --> G{User action}
  G -- Cmd01 Return --> H[Exit module, nothing submitted]
  G -- Cmd07 Accept --> I[Validate Year/Month, Excel flag, Run at Date and Time]
  I --> J{All validations passed}
  J -- No --> K[Show error message, return to selection screen]
  J -- Yes --> L[Resolve job queue from system option 8228]
  L --> M{Run at Date supplied}
  M -- Yes --> N[Submit SLM501JQ as deferred job with schedule date and time]
  M -- No --> O[Submit SLM501JQ immediately to the job queue]
  N --> P[Show background job message screen for job reference LMS_ActLst]
  O --> P
  P --> Q[Return to menu]
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Year/Month (Cmd07) | Must not be blank/zero | "Year / Month must not be blank." |
| V-002 | SCRN1 | Year/Month (Cmd07) | YYYYMM must form a real calendar date when treated as the 1st of the month | "Year/Month must be in YYYYMM format." |
| V-003 | SCRN1 | Year/Month (Cmd07) | Year must be within the system-maintained valid year range | Error text returned by the year range utility (DAT506) |
| V-004 | SCRN1 | Excel email flag (Cmd07) | Must be Y or N | "Please reply 'Y' or 'N' for download to excel file." |
| V-005 | SCRN1 | Run at Date (Cmd07) | If Run at Time is set, Run at Date must also be set | "Invalid Run at Date entered." |
| V-006 | SCRN1 | Run at Date (Cmd07) | Must be a valid calendar date (dd/mm/yyyy) | "Invalid Run at Date entered." |
| V-007 | SCRN1 | Run at Date (Cmd07) | Year must be within the system-maintained valid year range | Error text returned by the year range utility (DAT506) |
| V-008 | SCRN1 | Run at Date (Cmd07) | Cannot be before the current system date | "Run at Date cannot be before Current Date." |
| V-009 | SCRN1 | Run at Time (Cmd07) | If Run at Date is set, Run at Time must also be set | "Run at Time can only be 0 if the Run at Date is blank." |
| V-010 | SCRN1 | Run at Time (Cmd07) | Must be a valid hh:mm:ss with minutes and seconds <= 59 | "Invalid Run at Time entered." |
| V-011 | SCRN1 | Run at Time (Cmd07) | If the Run at Date is today, the time must not be in the past | "Invalid Run at Time entered." |

---

## 7. Data Entities

### System Control (MENUCTL)

**Purpose:** Shared screen header store. The staged SLM500 RPG reads only this file
(header text). The report data itself is read by the not-staged batch program SLM501JQ;
its data sources are "Unable to determine from source code."

| Business Field Name | Description |
|---|---|
| Control Key | Fixed value 1 for this chain |
| Screen Title / School Name | Header text shown on SCRN1 |

> **Note:** No business table is read or written by the staged SLM500/SLM500CL source. The
> LMS active student data consumed by the report lives in SLM501JQ, which is not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (group SCH, MINLVL 1, PRGNM SLM500) | Available (SCSRC, staged) |
| DATGET | Retrieve system date | Available (CTLSRC) |
| DATCHG | Date format conversion | Available (CTLSRC) |
| DAT508 | Screen system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC) |
| SGM525 | Calendar date validity check | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT506 | Valid year range check (option 9911/9912) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (YYMMDD to DDMMYYYY) | Available (CTLSRC, staged in _SUBPROGRAMS) |
| IDATE | Date validity check | Available (CTLSRC, staged in _SUBPROGRAMS) |
| MENU16 | System option lookup (option 8228 = report job queue) | Available (CTLSRC) |
| MSGJOBQ | Background job message screen | Available (CTLSRC) |
| SLM501JQ | Batch report job (submitted, not staged) | Not found (not staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read (chain) | Screen header text |
| OPTIONX | Read (chained inside DAT506, keys 9911/9912) | Valid year range configuration, read by the year range utility |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called from SLM500CL with user group 'SCH', MINLVL=1, program name 'SLM500' |
| Access level | Hardcoded as 1 in SLM500CL (&MINLVL); requires source change to modify |
| Failure behaviour | Silent exit to the calling menu when the cancel code is not 'OK' |
| Job submission | The report job runs under the submitting user's authority on the configured job queue |
| No data writes | The staged module writes no database records |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 7 elements, 60 characters each)
in SLM500. They are shown on the error line of SCRN1 (row 20).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Year / Month must not be blank." | Year/Month is zero/blank on Cmd07 |
| ERR,2 | "Invalid Run at Date entered." | Run at Date missing when a time is set; or not a valid calendar date |
| ERR,3 | "Run at Date cannot be before Current Date." | Run at Date earlier than the system date |
| ERR,4 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date is set |
| ERR,5 | "Invalid Run at Time entered." | Time out of range, minutes or seconds above 59, or same-day time in the past |
| ERR,6 | "Year/Month must be in YYYYMM format." | Year/Month does not form a real calendar month |
| ERR,7 | "Please reply 'Y' or 'N' for download to excel file." | Excel email flag is not Y or N |

> **Note:** In addition, the year-range utility (DAT506) can return its own 34-character
> error text for out-of-range years; that text is shown verbatim on the same error line.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Report program not staged | SLM501JQ (the actual listing) is not in the staged source. What is actually listed, filtered, and printed -- and whether the Excel email is produced there -- is "Unable to determine from source code." | BR-010 |
| Screen label inherited from another module | The screen caption reads "To Print Adm Fee Listing For Year / Month". The "Adm Fee Listing" wording does not match this module's purpose and appears carried over from another listing module. Users may be briefly confused by the label. | BR-003 |
| Cmd02 defined but unused | The display file defines command key CF02 on SCRN1, but the RPG has no handler for it; pressing Cmd02 does nothing observable. | -- |
| Deferred jobs need a reachable queue | If system option 8228 is misconfigured, the report job goes to the wrong queue (or fails); the user still sees the "job submitted" confirmation. | BR-010, BR-011 |
| Past-time check is same-day only | A run-at time earlier than now is rejected only when the run date is today; any future date is accepted regardless of the time. This is by design but worth knowing when scheduling. | BR-009 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in SLM500CL. | BR-002 |

---

## 12. Considerations for Modernisation

1. **Stage and document SLM501JQ.** The report job is the heart of this module and is not
   in the staged source; its selection logic, output format, and Excel email mechanism
   should be documented from its own source.
2. **Fix the inherited screen caption.** Replace "To Print Adm Fee Listing For" with text
   that names the LMS Active Student Listing.
3. **Remove or implement the dead Cmd02.** Either bind a useful action to it or drop it
   from the display file.
4. **Centralise date validation.** SLM500 calls four different date utilities (SGM525,
   DAT506, DAT505, IDATE) plus DATCHG for the same screen; a modern implementation can use
   native date data types and a single validation layer.
5. **Make the job queue option self-describing.** Option 8228 is an opaque number; a
   named configuration item would reduce misconfiguration risk.
6. **Add a submission failure message.** If the background submission fails, the user
   currently only sees the generic job message screen.

---

*End of SLM500 Business Rules Wiki (Business View v2.0)*
*Business rules traced to staged source: 01_SOURCE_FILE\SLM500CL_LMS_Active_Student_Listing\ (SLM500.RPG, SLM500CL.CLP, SLM500FM.DSPF)*
*Document standard: Business View v2 | December 2026*
