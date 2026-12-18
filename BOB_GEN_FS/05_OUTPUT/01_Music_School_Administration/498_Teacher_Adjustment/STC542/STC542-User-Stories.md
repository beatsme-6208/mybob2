# Teacher Adjustment
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Adjustment module
(STC542CL/STC542) from the perspective of the people who use it. Stories are written in
plain business language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Adjustment |
| Primary Program | STC542 |
| Controller | STC542CL |
| Menu | Music School Administration -- Teacher Payroll/Adjustment (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll / Adjustment |
| Primary Users | School administration users, payroll administrators, approvers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC542CL.clp, STC542.rpg, STC542FM.dspf (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open and use the module |
| Epic 2: Batch Lifecycle | US-002, US-003, US-004, US-005 | Search, view, add, amend, approve |
| Epic 3: Output and Guidance | US-006, US-007 | Printing, detail viewing, error messages |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Payroll/Adjustment | (option number not confirmed from source) | STC542CL |

---

## Epic 1: Access and Security

### US-001 | Secure Access to Teacher Adjustment

**As a** School Administration user,
**I want to** be sure that only authorised staff can open the Teacher Adjustment module,
**so that** payroll adjustment batches are protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity, then
  only users with a School User account and access level 1 or higher are allowed in;
  everyone else is turned away before the screen is shown.
- Given the school has no Teacher Payroll Processing Day set up, then the module blocks with
  "Teacher Payroll Processing Day not being set up !" at startup.
- Given I look up a batch, then the system checks my school access (SGM527) and my access
  level against the program access control for STC542 before showing the batch.

**Business Rules Covered:** BR-001, BR-002, BR-004

---

## Epic 2: Batch Lifecycle

### US-002 | Find and View an Adjustment Batch

**As a** Payroll Administrator,
**I want to** search for an adjustment batch and see its header information,
**so that** I can review the batch before acting on it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03 (Srch Adjustm Batch) on the entry screen, then the batch search opens
  and the batch I pick is loaded after the access checks pass.
- Given the batch is loaded, then SCRN2 shows the payment year/month, payment store/school,
  adjustment batch number, adjustment status, and the resolved descriptions (transaction
  type, status, user names for created/approved/processed, and the detail total).
- Given the batch does not exist, then "Batch record not exist, please check !" is shown.
- Given I lack school access, then "Batch is not accessible, please check your access
  school !" or "You are not allow to access the school Adjustment records !" is shown.

**Business Rules Covered:** BR-003, BR-004, BR-005, BR-011

---

### US-003 | Add a New Adjustment Batch

**As a** Payroll Administrator,
**I want to** create a new adjustment batch from this screen,
**so that** I can start recording adjustments for the current period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add Batch), then the batch create program (STC543) is called with
  adjust type '2' and the new record flow (ADDREC) runs, maintaining the detail record via
  STC545 -- or STC861 when the batch's school is store 150 (EDU).
- Given the batch number I entered was zero, then "Adjustment Batch Number cannot be zero !"
  is shown.

**Business Rules Covered:** BR-003, BR-006

---

### US-004 | Amend Adjustment Detail Records Under Controlled Rules

**As a** Payroll Administrator,
**I want** amendment of batch detail to be allowed only where business rules permit,
**so that** approved or non-adjustment batches cannot be altered.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02 (Maint Batch Detail) on the batch screen, when the batch type allows
  amendment (type 2 Adjustment only) and the payment month matches the approval window
  month, then the detail record is maintained through STC545 (or STC861 for store 150).
- Given the batch type is MC Ref, Exam, Incentive or Token (types 1, 3, 4, 5, 6, 7), then
  "Amendment not allow for MC Ref/Exam/Incentive/Token Batch." is shown.
- Given the payment month differs from the approval window month, then "Sorry, you are not
  allowed to MAINTAIN records !" is shown.

**Business Rules Covered:** BR-007

---

### US-005 | Approve a Batch Within the Approval Period

**As an** Approver with the special access level,
**I want** to approve a batch only while it is inside the approval period,
**so that** payroll adjustments are locked in on time.

**Priority:** P0 -- Must Have | **Confidence:** Medium (guard anomalies flagged)

#### Acceptance Criteria

- Given I press Cmd03 (Approve Batch) on the batch screen, when my access level meets the
  special level for STC542 (set at startup by the access checks) and the batch is within the
  approval period, then the batch is approved.
- Given I lack the special authority, then "Sorry, you are not authorised to Approve the
  batch !" is shown.
- Given the batch month is earlier than the approval window month, the intended message is
  "Batch past approval period.Not allow to approve." -- note: in the staged source the
  branch for this error is commented out and the flow falls through to the authority test;
  the effective behaviour needs production verification.

**Business Rules Covered:** BR-008

> **Traceability note:** the commented-out ERR,15 guard is flagged in the Business Rules
> Wiki (Known Gaps); the acceptance criteria state the intended behaviour.

---

## Epic 3: Output and Guidance

### US-006 | Print Batch Listings and View Batch Detail

**As a** Payroll Administrator,
**I want to** print the batch listing and open the batch detail view,
**so that** I have hard-copy and drill-down outputs for review.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd05 (Print), then the batch print controller STC546CL is called; it
  re-authenticates under program name 'STC546', determines the output queue from menu
  option 8228, and submits the print job.
- Given I press Cmd04 (View Batch Detail) on the batch screen, then the batch detail view
  program STC739 is called with the batch number and my user number. A type restriction on
  this action exists in the message table but its guard is commented out in the staged
  source, so all batch types are passed through.

**Business Rules Covered:** BR-009, BR-010

---

### US-007 | Clear Error Guidance When an Action Is Rejected

**As a** Payroll Administrator,
**I want** specific messages when my action is rejected,
**so that** I know exactly what to correct or who to ask.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given any action fails a check, then the matching message from the 15-entry message table
  is shown in the red ERROR field and the screen is re-displayed with my values intact:
  batch zero (ERR,1), batch not exist (ERR,3), no access (ERR,7/ERR,8), missing setup
  (ERR,9/ERR,10), not authorised to approve (ERR,11), maintain blocked (ERR,12), amendment
  not allowed (ERR,13).
- Given the module is rejected at the access gate, then it closes silently with no message.

**Business Rules Covered:** BR-001 through BR-010 (error messages)

---

## Known Gaps and Business Risks

| Gap | Impact on these stories |
|---|---|
| Commented-out approval-period guard (ERR,15) | US-005 acceptance criteria state intended behaviour; effective staged behaviour falls through to the authority test. |
| Commented-out view type guard (ERR,14) | US-006 detail view passes all batch types. |
| STPPDT date conversion anomaly | US-002 header display of the processed date may be mis-formatted; needs production verification. |
| STC739/STC546CL behaviour | Available as staged sources; their internal behaviour is documented in their own module sets. |

---

## Considerations for Modernisation

1. **Restore or remove the commented guards** so approval and view behaviour is explicit.
2. **One adjust-record program** instead of the STC545/STC861 store-150 split, unless the
   EDU-store rule is genuine.
3. **Surface access-level reasons** (which level, which program record) to reduce generic
   "not allowed" messages.
4. **Standardise error wording** and complete the truncated sentences.

---

*End of STC542 User Stories (Business View v2.0)*
*Traced to local staged source: STC542CL.clp, STC542.rpg, STC542FM.dspf*
*Document standard: Business View v2 | December 2026*
*Provenance: S498 documentation set -- copy+adapt of the S410 set (05_OUTPUT\01_Music_School_Administration\410_Teacher_Adjustment\STC542). S-No metadata updated to S498 (Teacher Adjustment, module S498). Spot-checked against staged sources 01_SOURCE_FILE\STC542_Teacher_Adjustment\ (STC542.rpg, STC542CL.clp, STC542FM.dspf) -- BR set, auth section, and file names current.*
