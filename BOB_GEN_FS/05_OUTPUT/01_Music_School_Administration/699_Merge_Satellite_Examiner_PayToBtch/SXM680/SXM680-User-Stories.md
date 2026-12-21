# Merge Satellite Examiner PayToBtch
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Merge Satellite Examiner PayToBtch module (S699, SXM680), written in
plain business language. Acceptance criteria are traceable to the staged source
(SXM680.RPG, SXM680CL.CLP, SXM680FM.DSPF).

## Metadata

| Item | Value |
|---|---|
| Module | S699 -- Merge Satellite Examiner PayToBtch |
| Primary Program | SXM680 |
| Controller | SXM680CL (SGM580 gate: function 'SCH', minimum level 1, program 'SXM680') |
| Menu | Music School Administration -- menu option "Merge Satellite Examiner PayToBtch" |
| Access Level | SGM580-gated entry plus SGM527 school-authority check on every pass |
| Source Files | 01_SOURCE_FILE\SXM680CL_Merge_Satellite_Examiner_PayToBtch\ (SXM680.RPG, SXM680CL.CLP, SXM680FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and batch selection | US-001, US-003, US-004 |
| Epic 2: Batch creation, merge and exit | US-002, US-005, US-006 |

## How to Access This Module

From the Music School Administration menu, select the option "Merge Satellite Examiner
PayToBtch". The controller SXM680CL authorises the user through SGM580 (function 'SCH',
minimum level 1); an unauthorised user sees no screen. The screen title reads "Merge
Satellite Examiner Fee To AdjBatch".

---

## Epic 1: Entry and batch selection

### US-001 | Merge satellite examiner fees for an exam period into an adjustment batch

**As a** school administration user,
**I want** to point an exam period's satellite examiner fees at a NEW Examiner Fee
adjustment batch,
**so that** the examiner fees flow into teacher payroll.

#### Acceptance Criteria

- On Accept, the batch number must not be blank, the batch must exist, its status must be
  'N' (NEW), its payroll month must equal the current payroll period, I must hold school
  authority for the batch's school, and its transaction type must be '3' (Examiner Fee).
- The exam period must not be blank, must be a valid year-month, and its year must be
  within the configured valid range.
- On success the merge program SXM681 is called with my user number, the payroll period,
  the exam period, and the batch number (its internals: Unable to determine from source
  code -- not staged).
- After the merge the screen re-displays for further use.
- Source: SXM680.RPG lines 121-181 (validations, accept gate, CALL SXM681).

### US-003 | Find an existing batch through the shared search

**As a** school administration user,
**I want** Cmd03 to open the shared batch search,
**so that** I can pick a batch I cannot remember the number of.

#### Acceptance Criteria

- Cmd03 calls STC544 in a loop with the batch number, the system year/month, and my user
  number; a picked number is validated and filled into the batch field.
- When the search ends without a pick, the screen flow continues with the current batch
  field value (a blank field is rejected on Accept).
- Source: SXM680.RPG lines 81-92.

### US-004 | Be blocked with clear reasons when the batch cannot be used

**As a** school administration user,
**I want** a specific message for each rejection reason,
**so that** I know what to fix.

#### Acceptance Criteria

- Messages: batch blank (ERR,1), not NEW (ERR,2), no school authority (ERR,3), wrong
  period (ERR,4), wrong type (ERR,5), exam period blank (ERR,6), exam period invalid
  (ERR,7), batch does not exist (ERR,8); a year-range failure shows DAT506's own text.
- Known defect: the missing-payroll-processing-day condition at startup reuses the ERR,5
  "NOT for Examiner Fee" text.
- Source: SXM680.RPG error table lines 239-246; usage lines 52, 122, 131, 154, 192-229.

---

## Epic 2: Batch creation, merge and exit

### US-002 | Create a fresh Examiner Fee batch for the merge

**As a** school administration user,
**I want** Cmd09 to create a new type-'3' Examiner Fee batch for the current payroll
period,
**so that** the examiner fees have their own payroll batch.

#### Acceptance Criteria

- Creation calls STC543 with my user number, the school number, the batch number, the
  current payroll period, status '1', new-record flag 'A', and batch type '3'.
- When the batch is created, the confirmation window SCRN2 shows the new batch number;
  Cmd07 closes it.
- Known gap: the window text reads "You have created Teacher Adjustment" (template
  wording, not examiner-fee-specific).
- Source: SXM680.RPG lines 95-118; SXM680FM.DSPF SCRN2 lines 69-84.

### US-005 | Be admitted only when authorised for the function and the school

**As a** system owner,
**I want** entry and merge gated by authorisation,
**so that** only users entitled to the function and to the school can merge.

#### Acceptance Criteria

- The controller calls SGM580 with function 'SCH', minimum level 1, and program name
  'SXM680'; a non-'OK' cancel code ends the program before any screen.
- On every validation pass SGM527 confirms my authority for the batch's school; a failure
  shows "You have no authority to access the Payroll Batch !".
- SXM681's own checks: Unable to determine from source code.
- Source: SXM680CL.CLP lines 20-27; SXM680.RPG lines 217-226.

### US-006 | Return to the menu without merging

**As a** school administration user,
**I want** Cmd01 to leave immediately,
**so that** I can back out before accepting.

#### Acceptance Criteria

- Cmd01 exits the program; no merge call is made.
- Source: SXM680.RPG line 77 (Cmd01 to END, SETON LR lines 183-184).

---

## Known Gaps and Business Risks

- SXM681 (the merge program) is NOT staged: merge behaviour is "Unable to determine from
  source code."
- The startup missing-processing-day condition reuses the ERR,5 "NOT for Examiner Fee"
  message.
- The school number used for creation and authority checks is not assigned in the staged
  member (origin: Unable to determine from source code).
- The MENUCTL screen-text chain fail indicator is set but never tested.

## Considerations for Modernisation

- Source SXM681 before migration; fix the reused ERR,5 startup message and the SCRN2
  template wording; clarify the school-number origin.

---

*End of SXM680 User Stories (Business View v2.0)*
