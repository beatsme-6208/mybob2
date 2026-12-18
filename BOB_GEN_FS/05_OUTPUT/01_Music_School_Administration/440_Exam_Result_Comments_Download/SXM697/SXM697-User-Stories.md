# Exam Result/Comments Download
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Exam Result/Comments Download** module (SXM697CL / SXM697 /
SXM697FM). Each story is traceable to source logic; acceptance criteria can be tested
directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Exam Result/Comments Download |
| Primary Program | SXM697 (OPM RPG) |
| Controller | SXM697CL (no SGM580 authority check -- see Known Gaps) |
| Menu | Examination menu (Cmd 01 = Return, Cmd 03 = Multi Exam, Cmd 07 = Accept Selections) |
| Access Level | None enforced in the CLP; menu entry + IBM i object authority only |
| Source Files | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\ (SXM697.RPG, SXM697CL.CLP, SXM697FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Choose what to download | US-001, US-002 |
| Epic 2: Schedule and submit | US-003, US-004 |
| Epic 3: Data integrity | US-005 |

## How to Access This Module

Start SXM697CL from the examination menu. The controller prepares a private work-file member
and shows the selection screen with Exam Code, Exam Period (YYYYMM), and optional Schedule
Run Date (DD/MM/YYYY) / Schedule Run Time (HH:MM:SS).

## Epic 1: Choose what to download

### US-001 | Select one examination code for download

As an examination administration user,
I want to pick one examination code and period for the result/comments download,
so that the batch processes only the exam I choose.

Acceptance Criteria:
- The exam code must exist in the examination master; an unknown code raises "Examination
  code does not exist, please check." (error 01) and the screen redisplays.
- A blank exam code is allowed and means "all" (screen hint "(Blank = all)"); the selection
  flag is set to 'N' and no work-file row is written for the code.
- The exam period (YYYYMM) is mandatory (error 02), must be a valid month (error 03) and
  must not be later than the current system month (error 04).
- On Accept, a valid single code is written to the session work file (exam number; only if
  not already present) and the selection flag is set to 'Y'.

### US-002 | Multi-select exam codes

As an examination administration user,
I want to select several exam codes at once with the multi-exam search,
so that I can download results for a group of exams in one run.

Acceptance Criteria:
- Cmd 03 opens the multi-exam search (SXM566).
- When the search returns the multi-selected flag 'Y', the exam-code field is write-protected
  and the screen shows "Multi-selected"; the normal work-file write is skipped because the
  selection was handled by the search program.
- When it does not, the flag resets to 'N' and single-mode behaviour resumes.

## Epic 2: Schedule and submit

### US-003 | Schedule the download run

As an examination administration user,
I want to schedule the download for a future date and time,
so that it runs outside working hours.

Acceptance Criteria:
- Leaving both run date and run time blank submits the job immediately.
- A run time without a run date raises "Invalid Run at Date entered." (error 06).
- The run date must be valid (format and year range) and not before the current date
  (error 07).
- The run time must be non-zero when a date is given (error 08), within 00:00:00-23:59:59
  with minutes and seconds <= 59, and not earlier than the current system time when the date
  is today (error 09).
- On Accept the controller resolves the job queue from menu option 8228 and submits job
  SXM698JQ with the selection flag, exam period and work member -- scheduled via SCDDATE/
  SCDTIME when a run date is given -- then messages the job queue.

### US-004 | Cancel without keeping a selection

As an examination administration user,
I want Cancel to leave no trace,
so that an abandoned selection is never downloaded.

Acceptance Criteria:
- Cmd 01 returns 'CANCEL'; the controller deletes all overrides and zaps the session's
  work-file member; no job is submitted.

## Epic 3: Data integrity

### US-005 | Have the selection validated before submission

As an examination administration user,
I want every field validated before the job is submitted,
so that the download job never runs with an invalid period or schedule.

Acceptance Criteria:
- Accept is only reachable when all validations pass (no error indicators set).
- The work-file write happens only after validation, and only for a valid, non-blank,
  single-mode exam code.
- Overrides are removed at the end of every CLP path.

## Known Gaps and Business Risks

- No SGM580 (or any) authority check in the CLP -- access control relies on menu placement
  and IBM i object authority; flagged as a control gap.
- SXM698JQ (the download job) and SXM566 (multi-exam search) are not staged; their internal
  behaviour is "Unable to determine from source code."
- MBRGET / ADDMBR / ZAPMBR are staged only as placeholders and classified Not found.
- ERR message 05 ("Exam Code is not valid.") is unreachable.
- The zeroed department/sub-department/class fields on the work-file row have no documented
  purpose in source.

## Considerations for Modernisation

- Add an authority check aligned with the SGM580 family pattern.
- Replace the member-override work pattern with a job-scoped design.
- Remove or wire up message 05; externalise error text.