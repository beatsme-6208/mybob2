# YMS Examiner Payment Reports
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **YMS Examiner Payment Reports** module (S484, primary program
SXM652). Roles in plain business terms; acceptance criteria traceable to staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S484 -- YMS Examiner Payment Reports |
| Primary Program | SXM652 (panel) with batch companion chain SXM651CL / SXM651JQ / SXM651 |
| Controller | None staged for the panel; SXM651CL is the per-exam submit controller |
| Menu | YMS Examiner Payment Reports (screen title "Generate YMS Examiner Payment Report") |
| Access Level | No CLP wrapper -- authorisation enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SXM652_YMS_Examiner_Payment_Reports\ (SXM652.RPG, SXM652FM.DSPF, SXM651.RPG, SXM651CL.CLP, SXM651JQ.CLP, SXM651RP.PRTF, SXM651R2.PRTF, SXM651R3.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request examiner payment reports | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004 |

## How to Access This Module

Menu: YMS Examiner Payment Reports. Screen SXM652 shows the exam period field, a
selection subfile of exam codes with descriptions, and the command line (Cmd01 Return,
Cmd06 Select All, Cmd07 Accept).

## Epic 1: Request examiner payment reports

### US-001 | Request examiner payment reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the examinations I want reported, and
accept,
So that the examiner payment (fee) reports are produced for exactly those examinations.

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
I want each selected exam's examiner payment report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM651CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM651JQ to it (BR-010).
- SXM651JQ overrides printer file SXM651RP (page size *N 240, 15 CPI) and printer file
  SXM651R2 (page size *N 132, 10 CPI), then calls report program SXM651 (BR-011).
- SXM651 produces the Examiner Fee Report (YMS & Satellite) from teacher, assignment,
  examiner-fee-rate and royalty data (BR-012).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

## Known Gaps and Business Risks

- File layouts for SXMEPRL1, SGMEXM, TCMST, SXMTCH, SXMERF and the other report-side
  files are not staged; statements rest on RPG usage only.
- No authority re-check inside the submit chain; no completion message to the user.

## Considerations for Modernisation

- Replace per-exam SBMJOB with a single batch job iterating the selection.
- Surface spool status to the user instead of fire-and-forget submission.

---

*End of SXM652 User Stories -- Business View v2.0, module S484.*