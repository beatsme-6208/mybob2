# Course Income Download By Sch/Base
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Course Income Download By Sch/Base** module (SPM165CL / SPM165 /
SPM165FM, batch companion SPM166JQ / SPM166), module S519. Each story is traceable to
source logic; acceptance criteria can be tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Course Income Download By Sch/Base -- S519 |
| Primary Program | SPM165 (OPM RPG, selection screen) |
| Controller | SPM165CL (submits batch job SPM166JQ) |
| Batch Job | SPM166JQ -> SPM167 (workfile build, not staged) -> SPM166 (CSV writer) -> SMLFTPC1 (delivery) |
| Menu | Finance/Payroll menu via SPM165CL |
| Access Level | No CLP auth call; enforced by calling menu and IBM i object authority; email gate active |
| Source Files | 01_SOURCE_FILE\SPM165_Course_Income_Download_By_Sch_Base\ (SPM165CL.CLP, SPM165.RPG, SPM165FM.DSPF, SPM166JQ.CLP, SPM166.RPG) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the download run | US-001, US-002, US-005 |
| Epic 2: Receive the download | US-003, US-004 |

## How to Access This Module

From the finance/payroll menu via SPM165CL. The screen "Course Income Download By
Sch/Base" (SPM165FM) shows Year/Mth From, To (YYYYMM), Run at Date/Time, the system date,
and "Cmd 01 = Return", "Cmd 07 = Accept Selections".

## Epic 1: Choose the download run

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
- With a run-at date the job is scheduled (SCDDATE/SCDTIME); the job name is SPM166JQ and
  it is submitted to the queue from option 8228; MSGJOBQ notifies.

Source: SPM165.RPG lines 168-277; SPM165CL.CLP lines 38-60.

### US-005 | Be limited to a 24-month range

**As a** system data administrator
**I want** the download range limited to 24 months
**So that** extraction jobs stay bounded in size and run time

Acceptance Criteria:
- If the From/To span exceeds 24 months, error 12 "Mth different between Fr & To Mth must
  be <= 24 mths." is shown.
- The span is computed as the numeric YYYYMM difference with a single 88 subtraction when
  the difference is above 88 (year-wrap compensation); behaviour beyond that is "Unable to
  determine from source code.".

Source: SPM165.RPG lines 157-166.

## Epic 2: Receive the download

### US-003 | Receive the per-school, per-base course income as a CSV file

**As a** finance user
**I want to** the range's course income downloaded as a CSV file summarised by school and
base
**So that** I can analyse school course income in a spreadsheet

Acceptance Criteria:
- The CSV has two header rows: a title row ("YMS Course Income", From Month, To month) and
  a column row ("School Name", "School", "School Total", and up to 12 base name columns).
- Each school has one row: school name, school number, school total, and one amount per
  base (transaction amount x quantity accumulated per base).
- The school total equals the sum of the school's base amounts.
- The base column set comes from the per-job base list (up to 12 bases, names from the
  course base file); which schools/bases are included is set by SPM167, which is not
  staged ("Unable to determine from source code.").
- The attachment is delivered as CSV (LF, PC ASCII) with a message file (CRLF).

Source: SPM166.RPG O-specs lines 316-740, GETDTA/GETAMT lines 74-195; SPM166JQ.CLP
lines 102-131.

### US-004 | Be required to have an email address

**As a** system administrator
**I want** only users with an email address to be able to submit the download
**So that** the delivered files can be tied to a named recipient

Acceptance Criteria:
- At start, the user's email address is checked (SGM670).
- A user without an email address sees error 08 "You do not have email address in employee
  master." and cannot proceed to accept.

Source: SPM165.RPG lines 41-47, 61-64.

## Known Gaps and Business Risks

- SPM167 (workfile builder) is not staged; the CSV's school/base population is "Unable to
  determine from source code.".
- The 24-month check uses an 88-normalisation applied once; multi-year span behaviour is
  "Unable to determine from source code.".
- If more than 12 bases are in the base list, only the first 12 become columns.
- The misc-transaction flag (indicator 31) is set in the writer but consumed nowhere in
  the staged code.
- The DSPF record text is stale ("Event performance reporting selection screen").

## Considerations for Modernisation

- Stage and document SPM167 to complete the download's end-to-end content.
- Replace the 88-normalisation with proper month arithmetic.
- Update the stale DSPF record text.
- Replace the per-job workfile-member pattern with a transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View user stories (S519) |
