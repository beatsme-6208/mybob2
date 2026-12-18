# YMS Exam Royalty Payable Reports
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **YMS Exam Royalty Payable Reports** module (S482, primary program
SXM655). Roles in plain business terms; acceptance criteria traceable to staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S482 -- YMS Exam Royalty Payable Reports |
| Primary Program | SXM655 (panel) with batch companion chain SXM656CL / SXM656JQ / SXM656 |
| Controller | None staged for the panel; SXM656CL is the per-exam submit controller |
| Menu | YMS Exam Royalty Payable Reports (screen title "Generate Exam Royalty Payable Report") |
| Access Level | No CLP wrapper -- authorisation enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SXM655_YMS_Exam_Royalty_Payable_Reports\ (SXM655.RPG, SXM655FM.DSPF, SXM656.RPG, SXM656CL.CLP, SXM656JQ.CLP, SXM656RP.PRTF, SXM656R2.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request exam royalty payable reports | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004 |

## How to Access This Module

Menu: YMS Exam Royalty Payable Reports. Screen SXM655 shows the exam period field, a
selection subfile of exam codes with descriptions, and the command line (Cmd01 Return,
Cmd06 Select All, Cmd07 Accept).

## Epic 1: Request exam royalty payable reports

### US-001 | Request royalty payable reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the examinations I want reported, and
accept,
So that the exam royalty payable reports are produced for exactly those examinations.

Acceptance Criteria:
- The exam period field accepts a six-digit year-month value; blank input is rejected
  with "Exam Period must not be blank." (BR-001).
- An invalid period format is rejected with "Exam Period not valid." (BR-002).
- Changing the period reloads the selection subfile from the exam period detail listing
  (BR-003), excluding void rows (BR-004) and duplicate exam codes (BR-005).
- On Accept with valid 'X' marks, the panel calls the submit controller once per marked
  exam, passing exam number, period, and fee id 0 (BR-010).

### US-002 | Select all listed exams at once

As a school administration user,
I want a Select All command,
So that I can request reports for every examination listed for the period without
marking each line individually.

Acceptance Criteria:
- Cmd06 sets the 'X' mark on every existing subfile line (BR-009).
- Lines added by a later period change start unmarked (subfile cleared and reloaded).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no exams exist for
it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; V-01..V-03).
- If the load finds no qualifying rows, "No Records available for select, please check."
  is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

## Epic 2: Batch submission and output

### US-004 | Receive one batch job per selected exam

As a school administration user,
I want each selected exam's royalty report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM656CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM656JQ to it (BR-010).
- SXM656JQ overrides printer files SXM656RP and SXM656R2 (page size *N 240, 15 CPI) and
  calls report program SXM656 (BR-011).
- SXM656 produces the Exam Royalty Payable Reports from royalty-rate and exam
  period data (BR-012).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

## Known Gaps and Business Risks

- File layouts for SXMEPRL1, SGMEXM, SXMRYTL1 are not staged; statements rest on RPG
  usage only.
- No authority re-check inside the submit chain; no completion message to the user.

## Considerations for Modernisation

- Replace per-exam SBMJOB with a single batch job iterating the selection.
- Surface spool status to the user instead of fire-and-forget submission.

---

*End of SXM655 User Stories -- Business View v2.0, module S482.*