# Satellite Exam Royalty Reports
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Satellite Exam Royalty Reports** module (S483, primary program
SXM679). Roles in plain business terms; acceptance criteria traceable to staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S483 -- Satellite Exam Royalty Reports |
| Primary Program | SXM679 (panel); report chain reached via SXM656CL / SXM656JQ / SXM656 with fee id 999 |
| Controller | None staged for the panel; SXM656CL is the per-exam submit controller (shared with module S482) |
| Menu | Satellite Exam Royalty Reports (screen title "Print Satellite Exam Royalty Payable Rpt") |
| Access Level | No CLP wrapper -- authorisation enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SXM679_Satellite_Exam_Royalty_Reports\ (primary: SXM679.RPG, SXM679FM.DSPF; staging overlap: SXM656.* members identical to the SXM655 folder copies) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request satellite royalty reports | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004 |

## How to Access This Module

Menu: Satellite Exam Royalty Reports. Screen SXM679 shows the exam period field, a
selection subfile of satellite exam codes with descriptions, and the command line
(Cmd01 Return, Cmd06 Select All, Cmd07 Accept).

## Epic 1: Request satellite royalty reports

### US-001 | Request satellite royalty reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the satellite examinations I want
reported, and accept,
So that the satellite exam royalty payable report is produced for exactly those
examinations.

Acceptance Criteria:
- The exam period field accepts a six-digit year-month value; blank input is rejected
  with "Exam Period must not be blank." (BR-001).
- An invalid period format is rejected with "Exam Period not valid." (BR-002).
- Changing the period reloads the selection subfile from the exam period detail listing,
  listing ONLY rows with a non-zero fee id (satellite family), excluding void rows
  (BR-003, BR-004) and duplicate exam codes (BR-005).
- On Accept with valid 'X' marks, the panel calls the shared submit controller once per
  marked exam, passing exam number, period, and fee id 999 (BR-010).

### US-002 | Select all listed exams at once

As a school administration user,
I want a Select All command,
So that I can request reports for every satellite examination listed for the period
without marking each line individually.

Acceptance Criteria:
- Cmd06 sets the 'X' mark on every existing subfile line (BR-009).
- Lines added by a later period change start unmarked (subfile cleared and reloaded).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no satellite exams
exist for it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; V-01..V-03).
- If the load finds no qualifying rows (for example, a period with only YMS exams),
  "No Records available for select, please check." is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

## Epic 2: Batch submission and output

### US-004 | Receive one batch job per selected exam via the shared royalty chain

As a school administration user,
I want each selected satellite exam's royalty report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM656CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM656JQ to it with fee id 999 (BR-010).
- SXM656JQ overrides printer files SXM656RP and SXM656R2 and calls report program
  SXM656, the shared Exam Royalty Payable Reports engine (BR-010).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

## Known Gaps and Business Risks

- Staging-folder overlap: SXM656.* members in this module's folder are byte-identical
  duplicates of the SXM655 folder copies; see the FS Technical Observations.
- File layouts for SXMEPRL1 and SGMEXM are not staged; statements rest on RPG usage.
- No authority re-check inside the submit chain; no completion message to the user.

## Considerations for Modernisation

- Merge with SXM655 into one parameterised panel; the only functional difference is the
  fee-id filter and the fee id passed to the submit chain (0 vs 999).
- Surface spool status to the user instead of fire-and-forget submission.

---

*End of SXM679 User Stories -- Business View v2.0, module S483.*