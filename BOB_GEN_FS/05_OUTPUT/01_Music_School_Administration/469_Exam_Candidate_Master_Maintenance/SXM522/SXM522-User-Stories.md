# Exam Candidate Master Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Candidate Master
Maintenance module (S469, SXM522CL / SXM522) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme. Acceptance
criteria are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Candidate Master Maintenance (S469) |
| Primary Program | SXM522 |
| Controller | SXM522CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users maintaining non-student exam candidates |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM522CL.CLP, SXM522.RPG, SXM522FM.DSPF (staged) |

---

## Story Map Overview

The 4 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry and head-office add gating |
| Epic 2: Finding Candidate Records | US-002 | Candidate search, payer search, roll-key browsing |
| Epic 3: Maintaining Candidate Records | US-003, US-004 | Add and detail maintenance (delegated) |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM522CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to Exam Candidate Master Maintenance

**As a** Examination Administration user,
**I want to** have my School User registration verified before the maintenance screen
opens,
**so that** only authorised users can reach candidate data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM522CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM522' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM522 is called with my user number
  and the search screen (SCRN1) opens.
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given my school-access list: at startup the program scans it for a store number 150;
  only when found is the Add Record key activated for me.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001, BR-002

---

## Epic 2: Finding Candidate Records

### US-002 | Locate a Candidate Record

**As a** Examination Administration user,
**I want to** find the candidate record I want to work on using several helpers,
**so that** I can reach it without knowing exact file keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a Candidate Reference# on the search screen and press Cmd07 (Accept):
  the program requires the reference not to be blank ("Candidate Reference# cannot be
  blank !") and the candidate record to exist ("Candidate record not exist, please
  check !"); on success the detail program (SXM521) is called with the reference and
  the candidate name is displayed.
- Given I press Cmd02: the Candidate search screen (SXM524) opens; picking a row returns
  a candidate reference number and name parts and the detail program is called;
  cancelling returns me to the search screen.
- Given I press Cmd03: the Payer search (SPM512) opens; picking a person returns a
  number, the name is concatenated (SST508), and the detail program is called;
  cancelling returns me to the search screen.
- Given I press the Roll up or Roll down key: the search screen steps to the first /
  last candidate record in file order, wrapping at the ends, and shows that record's
  concatenated name.
- Given the Candidate Type field: it is display-only; the program sets it (initial value
  '0') and shows its description from the field-description table.

**Business Rules Covered:** BR-003, BR-004, BR-006, BR-007, BR-008, BR-009, BR-011

---

## Epic 3: Maintaining Candidate Records

### US-003 | Add a New Candidate Record (Head-Office Users)

**As a** Head-office examination user (store-150 access),
**I want to** start a new non-student candidate record,
**so that** external candidates can be registered for exams.

**Priority:** P0 -- Must Have | **Confidence:** Medium (detail program not staged)

#### Acceptance Criteria

- Given my school-access list contains store 150: the Add Record key (Cmd09) is active;
  pressing it sets the add flag and calls the detail program (SXM521) in add mode.
- Given my school-access list does not contain store 150: the Add Record key is
  inactive and the program ignores Cmd09; no new record can be started.
- Given the detail program returns: the add flag is cleared and the search screen is
  re-displayed.
- Given the internal maintenance rules inside SXM521: Unable to determine from source
  code (SXM521 is not staged).

**Business Rules Covered:** BR-002, BR-010

### US-004 | Open a Candidate for Maintenance via the Detail Program

**As a** Examination Administration user,
**I want to** hand a located candidate to the detail maintenance program,
**so that** the candidate's record can be viewed and changed.

**Priority:** P0 -- Must Have | **Confidence:** Medium (detail program not staged)

#### Acceptance Criteria

- Given a candidate reference number is on the screen and the record exists: pressing
  Cmd07 calls SXM521 with my user number, the reference number, the candidate type, and
  the add flag.
- Given SXM521 returns: this program clears the add flag and re-displays the search
  screen; no file changes are made by SXM522 itself.
- Given the field-level rules inside SXM521 (what can be changed, validation, audit
  stamping): Unable to determine from source code (SXM521 is not staged).
- Given the former global-member search (Cmd04): it was removed from the source in
  September 2009 and is no longer available.

**Business Rules Covered:** BR-005, BR-010

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Detail program not staged | SXM521 performs all actual candidate maintenance; its rules cannot be documented from staging. | US-003, US-004 |
| Candidate search not staged | SXM524 (Cmd02) behaviour is documented from its call interface only. | US-002 |
| File definitions missing | SXMCAN, TBLFLD, SCHUALL1 definitions are not staged; full layouts are unknown. | US-002, US-004 |
| Empty error message | The candidate-type validation error has no message text (latent defect). | US-002 |
| Add gate is silent | Users without store-150 access see an inactive Add key with no explanation. | US-003 |

---

## Considerations for Modernisation

1. Recover SXM521 and SXM524 before migration -- without them the candidate data model
   and its maintenance rules are only half documented.
2. Recover SXMCAN, TBLFLD, and SCHUALL1 definitions (or rebuild from the live system).
3. Give the empty type-validation error message real text, or remove the dead path.
4. Explain the inactive Add key to users without head-office access.
5. Make the access level configurable instead of hardcoding MINLVL=1.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM522CL_Exam_Candidate_Master_Maintenance\ (SXM522CL.CLP, SXM522.RPG, SXM522FM.DSPF)*