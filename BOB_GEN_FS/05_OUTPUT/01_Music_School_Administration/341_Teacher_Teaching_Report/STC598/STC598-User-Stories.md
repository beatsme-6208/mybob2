# Teacher Teaching Report
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **Teacher Teaching Report** module (S341, program
STC598 / controller STC598CL). The module is a report-request screen: the user picks a report
month, optionally a scheduled run date and time, and the report itself is printed by a
background batch job.

Every acceptance criterion is traceable to the staged source files (STC598CL.CLP, STC598.RPG,
STC598FM.DSPF). Where the source cannot prove a behaviour, the criterion says so explicitly.

## Metadata

| Item | Value |
|---|---|
| Module | S341 -- Teacher Teaching Report |
| Primary program | STC598 (RPG request screen) |
| Controller | STC598CL (CL) |
| Menu | Teacher Teaching Report (menu item 8, teacher reporting group) |
| Access level | No in-module authority check (no SGM580); controlled by menu and object authority |
| Source files | STC598CL.CLP (61L), STC598.RPG (271L), STC598FM.DSPF (77L) |
| Batch program | STC600JQ (job TCH_TCHING) -- source not staged |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Selecting and Validating the Report Period | US-002 |
| Epic 3: Scheduling and Submitting the Report | US-003, US-004, US-005, US-006 |

## How to Access This Module

The user opens **Teacher Teaching Report** from the Music School Administration menu
(teacher reporting group, menu item 8). The menu calls STC598CL, which in turn opens the
request screen (STC598) pre-filled with the current year/month and today's date.

## Epic 1: Access

### US-001 | Open the Teacher Teaching Report request screen

As a school administration user,
I want to open the Teacher Teaching Report request screen,
so that I can request the monthly teacher teaching report.

**Acceptance criteria**

- The screen title reads "Teacher Teaching Count Printing Re-quest".
- The report year/month field is pre-filled with the current year/month in YYYYMM format.
- The run date field is pre-filled with today's date in DD/MM/YYYY format and the run time
  field is blank.
- The screen shows the system date and time, the standard centered header, and the screen
  name.
- Command keys available: Cmd01 = Return, Cmd07 = Accept Printing.

Source: STC598FM.DSPF (SCRN1 layout); STC598.RPG lines 31-46 (defaults).

## Epic 2: Selecting and Validating the Report Period

### US-002 | Choose and validate the report month

As a school administration user,
I want to enter the month for which I want the teacher teaching report,
so that the report covers exactly the period I need.

**Acceptance criteria**

- The report month is entered as a 6-digit YYYYMM value; it is mandatory.
- A blank (zero) month is rejected with "Report Printing Yr/Mth must not be blank !".
- A month that is not a real calendar month (e.g. month 13) is rejected with "Year/Month must
  be in YYYYMM format."
- A month whose year is outside the allowed system year range is rejected with the
  system-supplied year-range message.
- A month later than the current month is rejected with "Report Printing Yr/Mth not available
  for future month !".
- After an error the screen stays up, the error is displayed, and I can correct and re-submit.

Source: STC598.RPG lines 61-107; ERR messages 01, 02, 08.

## Epic 3: Scheduling and Submitting the Report

### US-003 | Schedule the report for a later date and time

As a school administration user,
I want to schedule the report for a specific future date and time,
so that it prints when I need it without staying at the terminal.

**Acceptance criteria**

- I can enter a run date in DD/MM/YYYY and a run time in HH:MM:SS.
- A run time without a run date is rejected ("Invalid Run at Date entered.").
- An invalid calendar run date is rejected; a run date outside the allowed year range is
  rejected with the system-supplied message.
- A run date earlier than today is rejected ("Run at Date cannot be before Current Date." or
  "Invalid Run at Date entered.").
- A run time of zero is rejected when a run date is entered ("Run at Time can only be 0 if the
  Run at Date is blank.").
- A run time outside 00:00:00-23:59:59 (including minutes or seconds over 59) is rejected
  ("Invalid Run at Time entered.").
- If the run date is today, the run time must be later than the current time; otherwise it is
  rejected.
- On accept, a batch job named TCH_TCHING is scheduled on the system-configured report job
  queue for the entered date and time, calling program STC600JQ with the selected year/month.

Source: STC598.RPG lines 109-216; STC598CL.CLP lines 45-51.

### US-004 | Submit the report for immediate execution

As a school administration user,
I want to submit the report without entering a run date and time,
so that it starts printing immediately.

**Acceptance criteria**

- If both the run date and the run time are left at zero, no date/time validation is performed.
- On accept, the batch job TCH_TCHING is submitted to run immediately on the system-configured
  report job queue (no schedule date).

Source: STC598.RPG lines 109-114; STC598CL.CLP lines 45, 55-57.

### US-005 | Receive confirmation that the print job was submitted

As a school administration user,
I want to be told that my report job was submitted,
so that I know the report is running and where to look for it.

**Acceptance criteria**

- After submission (scheduled or immediate), a job-submission message referencing the job name
  is posted to the user.
- The job queue used is the one configured for system option 9322 (the report job queue).

Source: STC598CL.CLP lines 36-40 (option 9322 lookup), 51 and 57 (MSGJOBQ call).

### US-006 | Cancel the request without printing

As a school administration user,
I want to return to the menu without submitting a report,
so that I can correct my selection or change my mind.

**Acceptance criteria**

- Pressing Cmd01 (Return) ends the module without submitting any job.
- No error is displayed and no file changes remain behind.

Source: STC598.RPG lines 54-57 (cancel code); STC598CL.CLP lines 28-30.

## Known Gaps and Business Risks

- No in-module user-authority check exists (the controller does not call SGM580). Who may
  request the report is controlled only by the menu and by IBM i object authority. See the
  Business Rules Wiki, Known Gaps item 1.
- The batch program (STC600JQ) source is not staged, so nothing can be promised
  about what the printed report actually contains; only the submission path is proven.
- Error-message reuse may confuse users: an invalid run date can display the
  "Year/Month must be in YYYYMM format." message, and an earlier-century run date displays
  "Invalid Run at Date entered."
- The immediate-run path posts the job message with a different casing ('Tch_tching') than the
  scheduled-run path ('Tch_Tching'); if matching is case-sensitive, the immediate-run
  confirmation may not appear.

## Considerations for Modernisation

- Add the standard authority check at the controller so access can be managed centrally by
  role.
- Use native date and time input instead of 6-digit numeric month and DD/MM/YYYY + HH:MM:SS
  fields, removing the need for eight shared date utilities.
- Consolidate the per-CL job submission block (option lookup, SBMJOB, MSGJOBQ, DLTOVR) into a
  shared report-submission service.
- Fix message reuse and the job-name casing inconsistency, and recover or re-document the
  STC600JQ batch program source.
