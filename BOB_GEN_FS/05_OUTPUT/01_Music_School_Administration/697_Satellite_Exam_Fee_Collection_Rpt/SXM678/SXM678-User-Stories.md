# Satellite Exam Fee Collection Rpt
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Satellite Exam Fee Collection Rpt** module (S697, primary
program SXM678). Roles are expressed in plain business terms. Each acceptance criterion
is testable and traceable to the staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S697 -- Satellite Exam Fee Collection Rpt |
| Primary Program | SXM678 (panel) with batch companion chain SXM654CL / SXM654JQ / SXM654 (shared, staged in the SXM653 folder) |
| Controller | None staged for the panel; SXM654CL is the per-exam submit controller |
| Menu | Satellite Exam Fee Collection Rpt (screen title "Print Satellite Exam Fee Collection Rpt") |
| Access Level | No CLP wrapper -- authorisation enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SXM678_Satellite_Exam_Fee_Collection_Rpt\ (SXM678.RPG, SXM678FM.DSPF); companion chain in 01_SOURCE_FILE\SXM653_YMS_Exam_Fee_Collection_Reports\ (SXM654.RPG, SXM654CL.CLP, SXM654JQ.CLP, SXM654RP.PRTF, SXM654R2.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request satellite exam fee collection reports | US-001, US-002, US-003 |
| Epic 2: Batch submission and output | US-004 |

## How to Access This Module

Menu: Satellite Exam Fee Collection Rpt. The screen shows the exam period field, a
selection subfile of exam codes with descriptions, and the command line (Cmd01 Return,
Cmd06 Select All, Cmd07 Accept). No CLP wrapper is staged; the menu calls the panel
program directly.

## Epic 1: Request satellite exam fee collection reports

### US-001 | Request satellite fee collection reports for selected exams of a period

As a school administration user,
I want to enter an exam period (YYYYMM), mark the satellite examinations I want
reported, and accept,
So that the satellite exam fee collection reports are produced for exactly those
examinations.

Acceptance Criteria:
- The exam period field accepts a six-digit year-month value; blank input is rejected
  with "Exam Period must not be blank." (BR-001).
- An invalid period format is rejected with "Exam Period not valid."; an out-of-range
  year is rejected with the year-range validator's own text (BR-002).
- Changing the period reloads the selection subfile from the exam period detail listing
  (BR-003), excluding void rows (BR-004) and duplicate exam codes (BR-005).
- On Accept (Cmd07) with valid 'X' marks, the panel calls the submit controller once
  per marked exam, passing exam number, period, and fee id 999 (BR-010).
- Only the Accept key submits; other command cycles re-display without submitting
  (BR-010).

### US-002 | Select all listed exams at once

As a school administration user,
I want a Select All command,
So that I can request reports for every examination listed for the period without
marking each line individually.

Acceptance Criteria:
- Cmd06 sets the 'X' mark on every existing subfile line (BR-009).
- Lines added by a later period change start unmarked (subfile is cleared and reloaded).
- Cmd06 never submits jobs; submission still requires Accept (BR-010).

### US-003 | Get immediate feedback for an invalid or empty exam period

As a school administration user,
I want the screen to tell me when my period entry is wrong or when no exams exist for
it,
So that I do not submit empty or meaningless report jobs.

Acceptance Criteria:
- Blank period, invalid format, and out-of-range year each stop processing with their
  specific message and re-display the screen (BR-001, BR-002; Validation Rules
  V-01..V-03).
- If the load finds no qualifying rows, "No Records available for select, please
  check." is shown (BR-008).
- Any selection mark other than blank/'X' is rejected with "Please key in 'X' to select
  exam code." and nothing is submitted (BR-007).

## Epic 2: Batch submission and output

### US-004 | Receive one batch job per selected exam

As a school administration user,
I want each selected exam's report generated in the background,
So that my workstation is not tied up while the reports print.

Acceptance Criteria:
- SXM654CL resolves the run queue from the menu control utility (queue reference 8228)
  and submits job SXM654JQ to it (BR-010).
- SXM654JQ overrides printer file SXM654RP (page size not limited, 15 CPI) and calls
  report program SXM654 (BR-011).
- SXM654 prints the Exam Fee Summary & Details report on printer files SXM654RP and
  SXM654R2; because the fee id is 999, the satellite family (no fee-id restriction) is
  reported, unlike the YMS panel which reports fee id 0 rows only (BR-012).
- For exam numbers 59 and 85 an additional PFT fee-rate line is included (BR-013).
- The panel returns to the user immediately after submitting the jobs; no on-screen
  print confirmation exists (Known Gaps).

## Known Gaps and Business Risks

- No entry CLP is staged for SXM678; the calling menu definition is not staged, so the
  menu-level access control: Unable to determine from source code.
- File layouts for SXMEPRL1, SGMEXM and the SXM654 report files are not staged;
  behaviour statements rest on RPG usage only.
- No authority re-check inside the submit chain; no completion message to the user.
- The panel is a cut-and-paste twin of SXM669 (S698) and SXM653 (S481); changes must be
  replicated across the family.

## Considerations for Modernisation

- Replace per-exam SBMJOB with a single batch job iterating the selection.
- Surface spool status to the user instead of fire-and-forget submission.
- Replace the hard-coded fee id magic numbers (0 / 999) with a documented enumeration.

---

*End of SXM678 User Stories -- Business View v2.0, module S697.*
