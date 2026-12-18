# Exam Grade Incentive Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Exam Grade Incentive Enquiry module (S500, SXM711), written in plain
business language. Acceptance criteria are traceable to the staged source (SXM711.RPG,
SXM711FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S500 -- Exam Grade Incentive Enquiry |
| Primary Program | SXM711 |
| Controller | None (no CLP staged -- direct menu call) |
| Menu | Exam / Teacher Payroll area -- exact menu option number not confirmed from source code |
| Access Level | Menu-level; per-record school access enforced in-program |
| Source Files | 01_SOURCE_FILE\SXM711_Exam_Grade_Incentive_Enquiry\ (SXM711.RPG, SXM711FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Summaries | US-001, US-002, US-003 |
| Epic 2: Drill-down | US-004 |
| Epic 3: Access and exit | US-005, US-006 |

## How to Access This Module

From the Music School Administration menu, select the option for Exam Grade Incentive
Enquiry. No CLP wrapper -- authorisation is enforced by the calling menu and IBM i object
authority, plus per-record school checks inside the program.

---

## Epic 1: Summaries

### US-001 | Summarise incentives for one teacher

**As a** school administration user,
**I want** to enter a teacher number and see that teacher's incentive summary rows,
**so that** I can review what a teacher has earned and been paid.

#### Acceptance Criteria

- The teacher-keyed detail list is read positioned on the teacher; only that teacher's
  records are considered.
- Each teacher/pay-month group shows: pay month, teacher#/name, pass count, payable amount.
- The paid amount is taken from the teacher payroll detail with payment code 'M'.
- Source: SXM711.RPG lines 216-236, 294-341, 314-321.

### US-002 | Summarise incentives for one payroll month across teachers

**As a** school administration user,
**I want** to enter a payroll year/month and see every teacher's summary for that month,
**so that** I can reconcile a payroll run.

#### Acceptance Criteria

- The pay-month-keyed detail list is read sequentially and filtered on the entered month.
- Exactly one of teacher# or pay month may be entered; entering both or neither is
  rejected with ERR,3 / ERR,2.
- The pay month must be a valid YYYYMM (SGM525) and within the DAT506 year range.
- Source: SXM711.RPG lines 105-160; error table lines 398-400.

### US-003 | See payable vs paid amounts and grand totals

**As a** school administration user,
**I want** each row to show payable and paid amounts, with grand totals in the footer,
**so that** I can spot gaps between entitlement and payment.

#### Acceptance Criteria

- Row amounts: Count (records), Amount Payble (sum of record amounts), Paid (payroll
  detail amount for payment code 'M', zero when absent).
- Footer totals: running sum of all payable and all paid amounts on the list.
- Source: SXM711.RPG lines 312-322, 337-378; SXM711FM.DSPF footer fields.

---

## Epic 2: Drill-down

### US-004 | Open the per-teacher or per-candidate detail view

**As a** school administration user,
**I want** to select a row with 'P' (incentive by teacher/pay month/exam month) or 'C'
(incentive by candidates),
**so that** I can inspect the underlying records.

#### Acceptance Criteria

- Sel='P' calls SXM712 with the row's teacher# and pay month.
- Sel='C' calls SXM713 with the teacher#, pay month, and two zero parameters.
- After the call the selection is cleared and the row refreshed.
- SXM712/SXM713 are not staged: their behaviour is "Unable to determine from source code."
- Source: SXM711.RPG lines 177-205; SXM711FM.DSPF Sel legend.

---

## Epic 3: Access and exit

### US-005 | Be limited to schools the user is authorised for

**As a** school administration user,
**I want** records from schools I cannot access to be hidden,
**so that** the list only shows data I am allowed to see.

#### Acceptance Criteria

- Each record's school is checked with SGM527 (user + school); a non-'Y' result skips the
  record silently.
- School 150 (EDU) records pass only when the user's default school is also 150.
- Voided records (status 'V') and school-code-0 records are always skipped.
- Source: SXM711.RPG lines 253-281.

### US-006 | Return to the menu without changing anything

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out of the enquiry.

#### Acceptance Criteria

- Cmd01 exits the program; the module performs no writes at all.
- Source: SXM711.RPG line 91; no output file operations in the source.

---

## Known Gaps and Business Risks

- SXM712/SXM713 (detail views) are NOT staged.
- Unauthorised/voided records are hidden silently.
- The paid amount uses a single-hit chain on the payroll detail -- multi-detail cases
  cannot be evaluated from source code.

## Considerations for Modernisation

- Source the detail-view programs, explain hidden records, and verify the paid-amount chain.

---

*End of SXM711 User Stories (Business View v2.0)*