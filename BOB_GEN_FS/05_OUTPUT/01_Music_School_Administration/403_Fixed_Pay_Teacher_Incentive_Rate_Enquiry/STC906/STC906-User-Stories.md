# Fixed Pay Tchr Incentive Rate Enq
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Fixed Pay Teacher
Incentive Rate Enquiry module (STC906CL / STC906) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Fixed Pay Tchr Incentive Rate Enq |
| Primary Program | STC906 |
| Controller | STC906CL |
| Menu | Music School Administration -- Fixed Pay / Teacher Incentive (option number not confirmed from source) |
| Business Area | Music School Administration -- Teacher Payroll (Fixed Pay) |
| Primary Users | Payroll administrators, auditors, fixed-pay rate reviewers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | STC906CL.CLP, STC906.RPG, STC906FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the enquiry (menu and delegate routes) |
| Epic 2: Browsing Rates | US-002, US-005 | Starting position and re-pointing the listing |
| Epic 3: Inspecting Rates | US-003 | Detail view with audit trail |
| Epic 4: Supporting Maintenance | US-004 | Record pick for the maintenance module |

---

## How to Access This Module

Two routes:

| Route | Menu / Caller | Called Program | Mode |
|---|---|---|---|
| Menu enquiry | Music School Administration -- Fixed Pay / Teacher Incentive (option not confirmed) | STC906CL -> STC906 | 'I' (enquiry) |
| Maintenance delegate | STC907 Cmd03 (Search Incentive Rate) | STC906 (direct call) | 'M' (selection) |

There is no authentication in the controller; access depends on menu visibility and IBM i
object authority.

---

## Epic 1: Access

### US-001 | Open the Rate Enquiry

**As a** payroll administrator or auditor,
**I want to** open the incentive rate enquiry from the menu,
**so that** I can review the rate table without touching the maintenance module.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, then the controller (STC906CL) calls the enquiry program
  with a zero start month and mode 'I'. No security check runs in the controller; the menu
  and IBM i object authority are the only gates.
- Given the program starts with a zero start month, then the listing opens positioned at
  the first ACTIVE rate record (End Month open-ended, or End Month at/after the current
  system month); if no record is active, it opens at the last record in the file.
- Given the subfile opens, then rows show Sel, Effective Month, End Month, Description, LA
  Hours From, LA Hours To and Allowance %.

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

**Screen:** Fixed Pay Teacher Incentive Pay Rate Enq (SCRN1, green-screen title 'STC906').
'Start at Effective Month' field at row 3. Column headers rows 5-6. Selection hint on the
command line: 'Sel: I-Enq'.

---

## Epic 2: Browsing Rates

### US-002 | Browse Rate Records from a Chosen Start Month

**As a** payroll administrator,
**I want to** start the listing at any Effective Month,
**so that** I can see the rates that applied in a particular period.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a Start Effective Month (YYYY/MM) and press Enter, then the month is
  validated (valid calendar date via the shared date check; within the allowed year range).
  Invalid input shows "Invalid date entered." or the range message and the listing is not
  reloaded.
- Given the month is valid (or blank/zero), then the subfile reloads with every rate
  record from that month to the end of the file.
- Given more than 15 rate records exist from the start month onward, then the one-shot
  load exceeds the 15-row subfile -- a known runtime risk (BR-003); there is no paging.

**Business Rules Covered:** BR-003, BR-004

#### User Interface

**Screen:** SCRN1. 'Start at Effective Month' input (row 3, col 28, 'YYYY/MM' edit).
Error message line (overlay SCRN3, row 22, blinking).

---

### US-005 | Re-point the Enquiry at a Different Start Month

**As a** payroll administrator,
**I want to** re-point the listing without leaving the screen,
**so that** I can compare periods quickly.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I change the Start Effective Month field and press Enter, then the change indicator
  triggers a full reload of the subfile from the new position.
- Given I leave the field at zero, then the listing reloads from the very start of the
  file.

**Business Rules Covered:** BR-004

#### User Interface

**Screen:** SCRN1 (same field as US-002).

---

## Epic 3: Inspecting Rates

### US-003 | View the Full Detail and Audit Trail of a Rate Record

**As a** payroll administrator or auditor,
**I want to** see a rate record's full definition and who last updated it,
**so that** I can verify what the system will apply and when it changed.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type 'I' in the Sel column of a row and press Enter, then the program chains the
  rate file on the row's key (Effective Month + End Month + LA Hours From) and opens the
  detail overlay (SCRN4) showing: Effective Month, End Month, Description, Working Hours
  From/To, the allowance percentage, and Last Updated By (number and name resolved from
  the School User master), Date and Time.
- Given the record cannot be chained (deleted since the listing loaded), then nothing
  opens and the selection is silently cleared.
- Given I press Cmd01 on the detail overlay, then it closes and the listing redisplays.
- Given the row's updater has no School User record, then the name stays blank (no error).

**Business Rules Covered:** BR-006, BR-007

#### User Interface

**Screen:** SCRN4 detail overlay (green-screen title 'STC906-2'). NOTE: the allowance %
field is labelled 'Token %' in the display source -- a copy-paste residue from the
token-rate sibling module; the value shown is the rate's Allowance %.

---

## Epic 4: Supporting Maintenance

### US-004 | Pick a Record for the Maintenance Module

**As a** payroll administrator working inside the maintenance module,
**I want to** search for a rate record from STC907 and pick it,
**so that** the maintenance screen opens on the record I chose.

**Priority:** P1 -- Should Have | **Confidence:** High (this story is realised through
STC907 Cmd03, documented as module S402)

#### Acceptance Criteria

- Given STC907 Cmd03 calls this program in mode 'M' with the current key pointers, then
  the selection hint changes to 'Sel: X-Sel Rec   I-Enq'.
- Given I type 'X' on a row and press Enter, then the row's Effective Month and LA Hours
  From are returned to the calling program and this program ends; STC907 then loads that
  record into its maintenance screen.
- Given I press Cmd01 without picking, then the program ends with the zero pointers intact
  and STC907 keeps me on its entry screen.
- Given I type 'X' in plain enquiry mode (launched from the menu), then nothing happens
  and the character is silently cleared -- picking is only available in selection mode.

**Business Rules Covered:** BR-005, BR-008

#### User Interface

**Screen:** SCRN1/SCRN2 with the selection-mode hint. The 'X' pick is only offered when
the program was called with mode 'M'.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Subfile overflow | The load writes every record from the start month to end of file into a 15-row subfile with no paging; more than 15 records overflow at runtime. | US-002, US-005 |
| No authentication | No security check in the controller or the program. | US-001 |
| Staged source truncated | The staged RPG ends after the first error-table entry; later messages may exist in the live member. | US-002 |
| DSPF label quirks | 'Token %' label on the Allowance % field; duplicated 'Working Hrs From:' label. Cosmetic. | US-003 |

---

## Considerations for Modernisation

1. **Add paging or a load cap** to the subfile (roll keys, as the sibling enquiries do).
2. **Add an authentication gate** in the controller.
3. **Fix the SCRN4 labels.**
4. **Make the selection return contract explicit** (return code + output parameters).
5. **Recover the full source member and the STCFIA DDL** before migration.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC906_Fixed_Pay_Tchr_Incentive_Rate_Enq\STC906FM.DSPF*