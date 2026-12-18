# Merge Lic/Sat Tchr Token To Adj
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Merge Lic/Sat Tchr Token
To Adj module (STC888C3 controller -> shared RPG STC888) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme.

**Staging note:** the STC888C3 controller IS staged locally
(01_SOURCE_FILE\STC888_Merge_Teacher_Token_To_Adj\STC888C3.CLP) despite the batch
instructions marking it "NOT STAGED"; this document is written from that staged CLP plus the
shared STC888 sources. Behaviour that cannot be proved from these sources reads exactly
"Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Merge Lic/Sat Tchr Token To Adj |
| Primary Program | STC888C3 (CLP controller; shared RPG STC888) |
| Controller | STC888C3CL (staged member STC888C3.CLP) |
| Menu | Music School Administration -- Teacher Payroll/Adjustment (option number not confirmed from source) |
| Parameters | GRP='LIC', PYT='C' |
| Business Area | Music School Administration -- Teacher Payroll / Adjustment |
| Primary Users | School administration users, payroll administrators |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC888C3.CLP (staged), shared STC888.RPG, STC888FM.DSPF (staged) |

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open and use the module |
| Epic 2: Merging Lic/Sat Token Payments | US-002, US-003, US-004 | Selecting a batch and merging token payments into it |
| Epic 3: Error Guidance | US-005 | Clear messages when the merge cannot proceed |

---

## Epic 1: Access and Security

### US-001 | Secure Access to Merge Lic/Sat Tchr Token To Adj

**As a** School Administration user,
**I want to** be sure that only authorised staff can open the Lic/Sat merge module,
**so that** teacher payroll adjustment batches are protected from unauthorised merging.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity, then
  only users with a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the check, then the merge screen (SCRN1) opens with the
  payroll process month pre-filled.
- Note: the access check runs under the shared program name 'STC888' -- the same profile as
  the comm-pay and fixed-pay variants; per-variant access control does not exist in source.

**Business Rules Covered:** BR-001

---

## Epic 2: Merging Lic/Sat Token Payments

### US-002 | See the Correct Payroll Process Month Automatically

**As a** Payroll Administrator,
**I want** the module to work out the current payroll process month for me,
**so that** I cannot accidentally merge token payments into the wrong period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, then the process month is derived from the school's Teacher
  Payroll Processing Day (current month, or next month when today has reached the processing
  day) and shown on the screen.
- Given the processing day record is missing, then "Payroll process month not found." is
  shown and the merge cannot proceed.

**Business Rules Covered:** BR-003 (shared behaviour, S407 BR-002)

---

### US-003 | Select an Existing Batch or Create a New Adjustment Batch

**As a** Payroll Administrator,
**I want to** pick an existing NEW adjustment batch from the batch search or create a new
one from this screen,
**so that** the merged Lic/Sat token payments land in the right batch.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (SearchBatch#), then the shared batch search (STC544) opens and the
  picked batch number is kept.
- Given I press Cmd09 (CrtNewBatch#), when the create program (STC543) succeeds with
  adjustment type '5', then the confirmation window SCRN2 is shown and Cmd07 continues on
  SCRN1 with the new batch number.

**Business Rules Covered:** BR-003 (shared behaviour, S407 BR-003)

---

### US-004 | Merge Lic/Sat Token Payments Only When Everything Checks Out

**As a** Payroll Administrator,
**I want** the system to fully validate the batch and the Lic/Sat token payment records
before merging,
**so that** the adjustment batch only receives legitimate, unprocessed token payments for
the current period and only for Licence/Satellite schools.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a batch number and press Cmd07 (Accept), when the batch exists, has status
  'N', belongs to the current payroll period, passes my school access check, is a Token Pay
  batch, and belongs to a Licence/Satellite payroll group, then the system proceeds to the
  token record checks.
- Given token payment records for the process month exist and are unprocessed, then their
  school/year/month identify the merge target.
- Given all checks pass and Cmd07 was pressed, then the merge program STC889 is called with
  my user number, the process month, the target school/year/month, the batch number, and the
  parameters 'LIC'/'C'.
- The Lic/Sat-specific behaviour of STC889 driven by WGRP='LIC': Unable to determine from
  source code (STC889 not staged).

**Business Rules Covered:** BR-002, BR-003 (shared behaviour, S407 BR-004 through BR-010)

---

## Epic 3: Error Guidance

### US-005 | Clear Error Guidance When the Merge Cannot Proceed

**As a** Payroll Administrator,
**I want** specific messages when my merge is rejected,
**so that** I know exactly what to correct.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given any validation fails, then the corresponding message from the shared error table is
  shown (batch blank, batch not found, not NEW, wrong period, no access, not token pay,
  token month blank/invalid, token record not found, already processed) and the screen is
  re-displayed with entered values for correction.
- The verbatim message list is identical to the S407 variant: see
  STC888-Business-Rules-Wiki.md section 10.

**Business Rules Covered:** BR-003 (shared behaviour, S407 BR-004 through BR-009)

---

## Known Gaps and Business Risks

| Gap | Impact on these stories |
|---|---|
| STC889 (merge program) not staged | US-004 cannot be verified beyond the hand-off point. |
| STCTPH/STCTPD file definitions not staged | Data-level verification of the token record checks is not possible from staging. |
| Instructions mark STC888C3 "NOT STAGED" | The controller was found staged locally; this document relies on that evidence and flags the discrepancy. |

---

## Considerations for Modernisation

1. **Per-variant access control** if the business intends it (currently shared PRGNM).
2. **One parameterised merge service** instead of three CLP variants.
3. **Document STC889** for the Lic/Sat semantics.

---

*End of STC888C3 User Stories (Business View v2.0)*
*Traced to local staged source: STC888C3.CLP, shared STC888.RPG, STC888FM.DSPF*
*Document standard: Business View v2 | December 2026*