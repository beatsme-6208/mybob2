# Merge Teacher Relief Payment Adjustment
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Merge Teacher Relief Payment Adjustment module (STC725). Each
story is traced to the staged source code (STC725CL.CLP, STC725.RPG, STC725FM.DSPF).
Roles are written in plain business terms.

---

## Metadata

| Property | Value |
|---|---|
| Module | S433 -- Merge Teacher Relief Payment Adjustment |
| Primary Program | STC725 |
| Controller | STC725CL |
| Menu | Merge Teacher Relief Payment Adjustment (exact option number not confirmed from source code) |
| Access Level | School User, minimum level 1 (SGM580); school access via SCHUAL |
| Source Files | 01_SOURCE_FILE\STC725_Merge_Teacher_Relief_Payment_Adjustment\ (STC725.RPG, STC725CL.CLP, STC725FM.DSPF) |

---

## Story Map Overview

| Epic | Stories | Summary |
|---|---|---|
| Epic 1: Access and Security | US-001 | School User authentication and school access authority |
| Epic 2: Payroll Period Context | US-002 | Target period derived from processing day |
| Epic 3: Choosing the Batch | US-003, US-004 | Search (Cmd03) or create (Cmd09) a batch |
| Epic 4: Merging | US-005 | Validate and merge via STC726 |

---

## How to Access This Module

From the Music School Administration menu, select Merge Teacher Relief Payment
Adjustment. The CLP checks School User authority (SGM580, minimum level 1, 'STC725')
and exits silently on failure. Screen SCRN1 opens showing the target payroll period and
the batch number field.

---

## Epic 1: Access and Security

### US-001 | Secure Access to Merge Teacher Relief Payment Adjustment

**As a** school administration user
**I want to** open the module only with a valid School User account and school access
**So that** payroll merges are restricted to authorised users

#### Acceptance Criteria

- SGM580 check ('SCH', min level 1, 'STC725') runs in the CLP; failure exits silently.
- Before merging, the user must have a User Access Level record (SCHUAL) for their
  user number + school number; otherwise "You have no authority to access the Payroll
  Batch."

Source: STC725CL.CLP lines 20-29; STC725.RPG lines 189-198.

---

## Epic 2: Payroll Period Context

### US-002 | See the Correct Payroll Period for the Merge

**As a** school administration user
**I want to** see the payroll year/month the merge will target, without typing it
**So that** I know which payroll cycle the relief payments will join

#### Acceptance Criteria

- At start-up the module reads the Teacher Payroll/Royalty Processing Dates file for
  the current month; if missing, "Payroll payment date for current month not found."
  and the module does not proceed.
- If today is on or after the monthly processing day, the target period is the next
  month (December rolls to January of the next year); otherwise it is the current
  month.
- The period is displayed read-only as YYYYMM; the check is repeated on every screen
  refresh.

Source: STC725.RPG lines 54-72, 84-89.

---

## Epic 3: Choosing the Batch

### US-003 | Find an Existing Payroll Batch

**As a** school administration user
**I want to** search for a payroll batch with Cmd03
**So that** I can merge the relief payments into an existing NEW adjustment batch

#### Acceptance Criteria

- Cmd03 calls the batch search (STC544) with the batch field, the current YYYYMM, and
  the user number.
- A returned batch is validated (exists, status 'N', period match, school access,
  type '1') and the validated batch is shown.
- An empty search result shows "Payroll Batch# must not be BLANK."

Source: STC725.RPG lines 94-105, 162-206.

---

### US-004 | Create a New Payroll Batch

**As a** school administration user
**I want to** create a new adjustment batch with Cmd09
**So that** relief payments can be merged when no suitable batch exists

#### Acceptance Criteria

- Cmd09 calls the batch creation program (STC543) with user number, school number,
  target period, new flag 'A', and adjustment type '1'.
- On confirmation, a window shows the newly created batch number ("You have created
  Teacher Adjustment, Batch# : ..."); Cmd07 continues to validation/merge; cancel
  returns to the main screen.
- The window was added 29 Apr 2014 to display the new batch number and avoid creating
  dummy batch numbers.

Source: STC725.RPG lines 109-137; STC725FM.DSPF lines 72-87.

---

## Epic 4: Merging

### US-005 | Merge the Relief Payment Adjustment into a Batch

**As a** school administration user
**I want to** accept (Cmd07) to merge my teacher's class-relief payment adjustment into
the payroll batch
**So that** the relief payment is paid through the teacher payroll cycle

#### Acceptance Criteria

- Cmd07 validates the batch: not blank (ERR 03), exists in the Payroll Transaction
  Header (ERR 06), status 'N' (ERR 07), payroll month equals the target period (ERR
  09), user school access exists (ERR 08), type '1' class relief (ERR 10).
- When all checks pass, the module calls STC726 with user number, target period, and
  batch number.
- The screen warns that void/change of payment adjustment is NOT allowed after merge.
- STC726's merge behaviour is not staged: "Unable to determine from source code."

Source: STC725.RPG lines 139-155, 162-206; STC725FM.DSPF lines 62-71.

---

## Known Gaps and Business Risks

- STC726 is not staged -- merge internals unknown.
- Messages 01, 02, 04, 05 are defined but never triggered (leftovers).
- Adjustment type '1' = class relief is an inference from error 10 wording and module
  purpose.
- Exact menu option number not confirmed from source code.

---

## Considerations for Modernisation

- Expose the payroll period computation as a service and show the processing-day
  rationale on screen.
- Replace the six-step validation chain with a single eligibility check.
- Make the post-merge irreversibility an explicit, testable domain rule.