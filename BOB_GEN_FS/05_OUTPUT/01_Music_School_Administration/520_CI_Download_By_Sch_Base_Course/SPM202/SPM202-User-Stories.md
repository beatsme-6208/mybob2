# CI Download By Sch/Base/Course
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **CI Download By Sch/Base/Course** module (SPM202CL / SPM202 /
SPM202FM, batch companion SPM203JQ / SPM203), module S520. Each story is traceable to
source logic; acceptance criteria can be tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | CI Download By Sch/Base/Course -- S520 |
| Primary Program | SPM202 (OPM RPG, selection screen) |
| Controller | SPM202CL (submits batch job SPM203JQ) |
| Batch Job | SPM203JQ -> SPM857 (workfile build, not staged) -> SPM203 (CSV writer) -> SMLFTPC1 (delivery) |
| Menu | Finance/Payroll menu via SPM202CL |
| Access Level | No CLP auth call; enforced by calling menu and IBM i object authority; email gate active |
| Source Files | 01_SOURCE_FILE\SPM202_CI_Download_By_Sch_Base_Course\ (SPM202CL.CLP, SPM202.RPG, SPM202FM.DSPF, SPM203JQ.CLP, SPM203.RPG) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the download run | US-001, US-002 |
| Epic 2: Receive the download | US-003, US-004 |

## How to Access This Module

From the finance/payroll menu via SPM202CL. The screen "Course Income Download By
Sch/Course" (SPM202FM) shows Date From, To (DD/MM/YYYY), Run at Date/Time, the system
date, and "Cmd 01 = Return", "Cmd 07 = Accept Selections".

## Epic 1: Choose the download run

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
- A blank date with a time set shows error 06; an invalid date shows error 06; a past date
  shows error 07.
- An invalid time shows error 09; a zero time with a date set shows error 08; a past time
  on a same-day date shows error 09.
- With a run-at date the job is scheduled (SCDDATE/SCDTIME); the job name is SPM203JQ and
  it is submitted to the queue from option 8228; MSGJOBQ notifies.

Source: SPM202.RPG lines 154-263; SPM202CL.CLP lines 38-60.

## Epic 2: Receive the download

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
- Course transactions show the course name and description (from the course unit and
  course category files); misc-income transactions (types 04/24/44) show the course name
  "MISC" with a blank description.
- School name comes from the school list (blank if not found); base description comes from
  the course base file at base level.
- Which schools/bases/courses are included is set by SPM857, which is not staged ("Unable
  to determine from source code.").
- The attachment is delivered as CSV (LF, PC ASCII) with a message file (CRLF).

Source: SPM203.RPG lines 51-128, O-specs lines 166-248; SPM203JQ.CLP lines 99-128.

### US-004 | Be required to have an email address

**As a** system administrator
**I want** only users with an email address to be able to submit the download
**So that** the delivered files can be tied to a named recipient

Acceptance Criteria:
- At start, the user's email address is checked (SGM670).
- A user without an email address sees error 10 "You do not have email address in employee
  master." and cannot proceed to accept.

Source: SPM202.RPG lines 41-47, 61-64.

## Known Gaps and Business Risks

- SPM857 (workfile builder, shared with SPM854) is not staged; the CSV's population is
  "Unable to determine from source code.".
- The 24-month span check is commented out (error 11 dead) and there is no "To <= current
  date" check; arbitrarily large or future ranges are not caught pre-submit.
- The WRKDLC member is created by the driver but not opened by the staged writer.
- The DSPF record text is stale ("Event performance reporting selection screen").

## Considerations for Modernisation

- Stage and document SPM857 to complete the download's end-to-end content.
- Re-enable or formally remove the 24-month span check; add a "To <= current date" guard.
- Update the stale DSPF record text.
- Replace the per-job workfile-member pattern with a transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View user stories (S520) |
