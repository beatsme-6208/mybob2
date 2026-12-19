# Course Income Extract and Download
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Course Income Extract and Download** module (SPM854CL / SPM854 /
SPM854FM, batch companion SPM855JQ), module S518. Each story is traceable to source logic;
acceptance criteria can be tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Course Income Extract and Download -- S518 |
| Primary Program | SPM854 (OPM RPG, selection screen) |
| Controller | SPM854CL (submits batch job SPM855JQ) |
| Batch Job | SPM855JQ -> SPM857 (workfile build, not staged) -> SPM858 (extract write, not staged) -> SMLFTPC1 (delivery) |
| Menu | Finance/Payroll menu via SPM854CL |
| Access Level | No CLP auth call; enforced by calling menu and IBM i object authority; email gate commented out |
| Source Files | 01_SOURCE_FILE\SPM854_Course_Income_Extract\ (SPM854CL.clp, SPM854.rpg, SPM854FM.dspf) and 01_SOURCE_FILE\_SUBPROGRAMS\SPM855JQ.clp |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose the extract run | US-001, US-002 |
| Epic 2: Receive the extract | US-003, US-004 |

## How to Access This Module

From the finance/payroll menu via SPM854CL. The screen "Course Income Extract & Download"
(SPM854FM) shows the Extract Month (YYYYMM), Run at Date/Time, the system date, and
"Cmd 01 = Return", "Cmd 07 = Accept Selections".

## Epic 1: Choose the extract run

### US-001 | Choose the extract month

**As a** finance user
**I want to** enter the month for which to extract course income
**So that** the extraction covers exactly that month's transactions

Acceptance Criteria:
- The Extract Month is entered as 6 numeric digits (YYYYMM).
- A blank month shows error 01 "Report month must not be blank !".
- A malformed month shows error 02 "Report month must be in YYYYMM format."
- A future month (greater than the system month shown on screen) shows error 03 "Report
  month must be <= system month.".
- The batch job extracts the month's transactions from the school audit log (centre
  indicator = 1, transaction day 01 to 31 of the month).

Source: SPM854.rpg lines 68-111; SPM855JQ.clp lines 51-62.

### US-002 | Schedule or run the extract immediately

**As a** finance user
**I want to** optionally schedule the extraction for a later date/time
**So that** the run happens when I want without me being at the terminal

Acceptance Criteria:
- Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS) are optional; if both are zero the
  run is immediate.
- A blank date with a time set shows error 04; an invalid date shows error 04; a date
  before the current date shows error 05.
- An invalid time (range, minutes, seconds) shows error 07; a zero time with a date set
  shows error 06; a past time on a same-day date shows error 07.
- With a run-at date the job is scheduled (SCDDATE/SCDTIME); the job name is SPM855JQ and
  it is submitted to the queue from option 8228; MSGJOBQ notifies.

Source: SPM854.rpg lines 116-221; SPM854CL.clp lines 36-57.

## Epic 2: Receive the extract

### US-003 | Have the month's course income extracted into files

**As a** finance user
**I want to** the month's course income extracted into an attachment file and a message
file
**So that** another system or person can consume the data

Acceptance Criteria:
- The batch job creates per-job members for the workfiles and clears the school
  course-income workfile before building it.
- SPM857 builds the workfile from the month's audit records and SPM858 writes the extract
  rows; the exact scope and row layout are "Unable to determine from source code." (both
  not staged).
- A message file (CRLF, fixed) is built from the post file and a TXT attachment (LF, PC
  ASCII) from the extract workfile; the email title is "Course Income Download".
- The workfile members are deleted on completion.

Source: SPM855JQ.clp lines 44-67, 68-82, 97-99.

### US-004 | Have the files delivered to the configured targets

**As a** finance user
**I want to** the files delivered to the configured mail server locations
**So that** the downstream system picks them up automatically

Acceptance Criteria:
- The message target and attachment target are read from menu options 0200 and 0214.
- SMLFTPC1 uploads the message file and the TXT attachment to those targets.
- If a required file cannot be opened (CPF2817), the job stops before any mail is sent.
- The user's email address is not checked: the SGM670 email gate is commented out, so the
  extract can run for a user without an email address.

Source: SPM855JQ.clp lines 83-95; SPM854.rpg lines 42-48, 62-65.

## Known Gaps and Business Risks

- SPM857 and SPM858 are not staged; the extract scope (schools/bases) and the exact
  attachment content are "Unable to determine from source code.".
- The email-address gate is disabled (dead code); delivery depends on the MENU55 targets
  only.
- The DSPF record text is stale ("Event performance reporting selection screen").

## Considerations for Modernisation

- Re-enable or remove the SGM670 email gate.
- Stage and document SPM857/SPM858 to complete the extract's end-to-end content.
- Replace the per-job workfile-member pattern with a transaction-scoped mechanism.

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View user stories (S518) |
