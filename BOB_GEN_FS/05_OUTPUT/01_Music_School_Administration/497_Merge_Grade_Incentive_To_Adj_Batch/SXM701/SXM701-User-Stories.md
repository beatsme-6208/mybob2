# Merge Grade Incentive To Adj Batch
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Merge Grade Incentive To Adj Batch module (S497, SXM701), written in
plain business language. Acceptance criteria are traceable to the staged source (SXM701.RPG,
SXM701FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S497 -- Merge Grade Incentive To Adj Batch |
| Primary Program | SXM701 |
| Controller | None (no CLP staged -- direct menu call) |
| Menu | Exam / Teacher Payroll area -- exact menu option number not confirmed from source code |
| Access Level | Menu-level; no in-program SGM580 gate |
| Source Files | 01_SOURCE_FILE\SXM701_Merge_Grade_Incentive_To_Adj_Batch\ (SXM701.RPG, SXM701FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Batch selection | US-001, US-003, US-004, US-005 |
| Epic 2: Batch creation and merge | US-002, US-006 |

## How to Access This Module

From the Music School Administration menu, select the option for Merge Grade Incentive To
Adj Batch. No CLP wrapper -- authorisation is enforced by the calling menu and IBM i object
authority.

---

## Epic 1: Batch selection

### US-001 | Merge generated incentives into an adjustment batch

**As a** school administration user,
**I want** to point an exam period's generated incentives at a NEW type-7 adjustment batch,
**so that** the incentives flow into teacher payroll.

#### Acceptance Criteria

- On Accept, the batch number must not be blank, the batch must exist, its status must be
  'N' (NEW), its payment month must equal the current window month, and its type must be
  '7'.
- The user must hold a school-access record (SCHUAL) for the batch's school.
- On success the merge program SXM702 is called with payment month, exam period, and batch
  number (its internals: Unable to determine from source code -- not staged).
- Source: SXM701.RPG lines 181-246.

### US-003 | Reuse a NEW batch I already created

**As a** school administration user,
**I want** the program to remember a NEW type-7 batch I created for this payment month,
**so that** I do not create duplicates.

#### Acceptance Criteria

- On startup the program scans the batch header list for a record with zero amount, this
  user as creator, status 'N', and type '7' for the current payment month.
- When found, the batch number pre-fills and further creation attempts are refused with
  "Payroll Batch# created by you and zero amt exist."
- Source: SXM701.RPG lines 88-101, 139-143.

### US-004 | Find an existing batch through the shared search

**As a** school administration user,
**I want** Cmd03 to open the shared batch search,
**so that** I can pick a batch I cannot remember the number of.

#### Acceptance Criteria

- Cmd03 calls STC544 with the current batch number, system year/month, and my user number;
  a picked number fills the batch field.
- Source: SXM701.RPG lines 122-134.

### US-005 | Be blocked with clear reasons when the batch cannot be used

**As a** school administration user,
**I want** a specific message for each rejection reason,
**so that** I know what to fix.

#### Acceptance Criteria

- Messages: batch blank (ERR,1), batch not exist (ERR,2), not NEW (ERR,3), wrong period
  (ERR,5), wrong type (ERR,6), no incentive record (ERR,7), creation cancelled / no school
  access (ERR,8), own NEW batch exists (ERR,9).
- Known defect: the ERR,6 text names "Student leave relief payment" although the check is
  for type '7'.
- Source: SXM701.RPG error table lines 256-264.

---

## Epic 2: Batch creation and merge

### US-002 | Create a dedicated new batch for the merge

**As a** school administration user,
**I want** Cmd09 to create a fresh type-7 adjustment batch,
**so that** the incentives have their own payroll batch.

#### Acceptance Criteria

- Creation requires: no pre-existing own NEW batch, and an incentive record for the
  payment (From Exam Period resolves from the incentive detail list).
- STC543 creates the batch with ADJTYP='7' for the current payment month.
- On success the confirmation window shows the new batch number; Cmd07 continues.
- Source: SXM701.RPG lines 137-176; SXM701FM.DSPF SCRN2 window.

### US-006 | Return to the menu without merging

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out before accepting.

#### Acceptance Criteria

- Cmd01 exits the program; no merge call is made.
- Source: SXM701.RPG lines 117-118.

---

## Known Gaps and Business Risks

- SXM702 (the merge program) is NOT staged: merge behaviour is "Unable to determine from
  source code."
- The ERR,6 message text mismatches the type-7 check.
- No CLP wrapper: entry security relies entirely on the menu.

## Considerations for Modernisation

- Source SXM702 before migration; fix message texts; consider a secured entry point.

---

*End of SXM701 User Stories (Business View v2.0)*