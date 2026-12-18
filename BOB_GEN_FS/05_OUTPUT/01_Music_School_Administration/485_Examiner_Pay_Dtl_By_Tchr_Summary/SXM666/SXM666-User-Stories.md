# Examiner Payment Details By Teacher and Summary
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the **Examiner Payment Details By Teacher / Summary** module (S485,
primary program SXM666, wrapper CLP SXM666CL). Roles in plain business terms;
acceptance criteria traceable to staged source.

## Metadata

| Item | Value |
|---|---|
| Module | S485 -- Examiner Payment Details By Teacher / Summary |
| Primary Program | SXM666 (panel), wrapped by SXM666CL (authorisation + submit) |
| Batch chain | SXM667JQ (submit job) -> SXM667 (report) -> SXM688CL (Not found) |
| Menu | Examiner Payment Details By Teacher / Summary (screen title "Examiner Payment By Teacher#/Summary") |
| Access Level | SXM666CL wrapper: SGM580 authorisation, group SCH, minimum level 1, program 'SXM666' |
| Source Files | 01_SOURCE_FILE\SXM666_Examiner_Pay_Dtl_By_Teacher_Summary\ (SXM666.RPG, SXM666CL.CLP, SXM666FM.DSPF, SXM667.RPG, SXM667JQ.CLP, SXM667RP.PRTF, SXM667R2.PRTF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Request examiner payment reports | US-001, US-002 |
| Epic 2: Scheduling | US-003 |
| Epic 3: Feedback and access control | US-004, US-005 |

## How to Access This Module

Menu: Examiner Payment Details By Teacher / Summary. The wrapper CLP checks authority
first; the panel shows Exam Period, Print For option, Run at Date and Run at Time
fields, then the command line (Cmd01 Return, Cmd07 Accept).

## Epic 1: Request examiner payment reports

### US-001 | Request examiner payment reports for one exam period by family

As a school administration user,
I want to enter an exam period (YYYYMM), choose which examination family to print, and
accept,
So that the examiner payment detail report is produced for exactly that scope.

Acceptance Criteria:
- Blank period is rejected with the "Exam Period must not be blank." message (BR-002).
- Period format (SGM525) and year range (DAT506) failures each re-display the screen
  with the specific error (BR-002; V-03, V-04).
- The family option must be 1, 2 or 3; blank gives the blank-option error and any
  other value gives the invalid-option error (BR-003; V-05, V-06).
- On success the panel sets command key 'KG' and the wrapper submits the batch job
  (BR-007, BR-008).

### US-002 | Print the YMS, Satellite, or both families in one request

As a school administration user,
I want one request to cover YMS exams, Satellite exams, or both,
So that I do not have to run the report twice for combined periods.

Acceptance Criteria:
- Option 1 maps to fee id 0 (YMS), option 2 to fee id 100 (Satellite), option 3 to
  fee id 999 (Both) inside the batch job SXM667JQ (BR-009).
- SXM667 runs its print-data routine twice (with and without the pad area) and filters
  fee ids so option 0 matches YMS rows and option 100 matches Satellite rows (BR-009).
- Output spools to printer files SXM667RP and SXM667R2 (BR-009).

## Epic 2: Scheduling

### US-003 | Schedule the report job for a future date and time

As a school administration user,
I want to hand the request to the system at a chosen date and time,
So that heavy reporting runs off-peak without my staying at the screen.

Acceptance Criteria:
- A run-at date earlier than the current date is rejected (BR-004; V-07).
- A run-at date with a zero/blank time is rejected -- the time is required (BR-005;
  V-08).
- An invalid clock time is rejected (BR-006; V-09).
- When both date and time are supplied, the wrapper's SBMJOB carries SCDDATE/SCDTIME
  so the job runs at that moment; otherwise it runs immediately (BR-008).

## Epic 3: Feedback and access control

### US-004 | Get immediate feedback for every invalid entry

As a school administration user,
I want each of my entry mistakes reported specifically,
So that I can correct it without trial and error.

Acceptance Criteria:
- Errors 03-08 are raised for the specific conditions listed in the Validation Rules
  table of the BR wiki, and the screen re-displays for correction.
- Validator programs (SGM525, DAT506) supply their own error text (BR-002).

### US-005 | Be authorised before the module opens

As a system administrator,
I want the module gated by the standard authorisation utility,
So that only users holding SCH-group level 1 authority for SXM666 can use it.

Acceptance Criteria:
- SXM666CL reads the user profile and calls SGM580 with program 'SXM666', group 'SCH',
  minimum level 1; unless 'OK' is returned the panel never opens (BR-001; V-01).
- If the user exits the panel with command key 'KA' (Return), the wrapper ends without
  submitting any job (BR-008).

## Known Gaps and Business Risks

- SXM688CL (called by SXM667JQ after SXM667) is Not found in staging; its role and
  failure behaviour cannot be documented.
- File layouts for SXMEPRL3, TCMST, SXMTCH and SFCSTR are not staged.
- No completion confirmation is returned to the user for scheduled jobs.

## Considerations for Modernisation

- Replace SCDDATE/SCDTIME scheduling with a proper job-scheduler with feedback.
- Surface spool status after submit instead of fire-and-forget.

---

*End of SXM666 User Stories -- Business View v2.0, module S485.*