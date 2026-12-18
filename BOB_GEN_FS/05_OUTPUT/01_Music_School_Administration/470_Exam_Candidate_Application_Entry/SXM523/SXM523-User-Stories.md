# Exam Candidate Application Entry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Candidate
Application Entry module (S470, SXM523CL / SXM523) from the perspective of the people
who use it. Stories are written in plain business language, grouped by theme.
Acceptance criteria are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Candidate Application Entry (S470) |
| Primary Program | SXM523 |
| Controller | SXM523CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users entering and maintaining exam applications |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM523CL.CLP, SXM523.RPG, SXM523FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry via the School User check |
| Epic 2: Finding Applications | US-002, US-003 | Application search, roll-key browsing, subjects-taken view |
| Epic 3: Maintaining Applications | US-004, US-005 | Add and change with Crestar protection (delegated) |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM523CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to Exam Candidate Application Entry

**As a** Examination Administration user,
**I want to** have my School User registration verified before the entry screen opens,
**so that** only authorised users can reach examination application data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM523CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM523' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM523 is called with my user number
  and the entry screen (SCRN1) opens.
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001

---

## Epic 2: Finding Applications

### US-002 | Locate an Examination Application

**As a** Examination Administration user,
**I want to** find the application I want to work on using several helpers,
**so that** I can reach it without memorising application numbers.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type an Exam Application# on the screen and press Cmd07 (Accept): the program
  requires the number not to be blank ("Examination Application# cannot be blank !") and
  the application record to exist ("Examination Application# not exist, please check
  !"); on success the candidate name and type description are shown and the detail
  program is called.
- Given I press Cmd02: the Application search screen (SXM536) opens; picking a row
  returns an application number -- the record is loaded (candidate reference and type)
  and the detail program is called; a number with no record shows the "not exist"
  error; cancelling returns me to the screen.
- Given I press the Roll up or Roll down key: the screen steps to the first / last
  application record in file order, wrapping at the ends, and shows that record's
  candidate name (resolved by type: Student Master for type '1', Exam Candidate file
  otherwise) and type description.

**Business Rules Covered:** BR-002, BR-005, BR-006, BR-008, BR-010

### US-003 | View the Subjects Taken for an Application

**As a** Examination Administration user,
**I want to** see which subjects a candidate has taken for an application,
**so that** I can verify eligibility before maintaining the application.

**Priority:** P1 -- Should Have | **Confidence:** Medium (view program not staged)

#### Acceptance Criteria

- Given an application is loaded and exists: pressing Cmd03 prepares the view context
  -- the application number, the exam grade name (from the Exam Grade Master), the
  candidate name, the candidate type description, and a status flag ('C' when the
  application status is 'C', otherwise blank) -- and calls the subjects-taken view
  program (SXM537).
- Given no application number is on the screen: the message "Examination Application#
  cannot be blank !" is shown.
- Given the application record does not exist: the message "Examination Application#
  not exist, please check !" is shown.
- Given the internal display rules inside SXM537: Unable to determine from source code
  (SXM537 is not staged).

**Business Rules Covered:** BR-003, BR-008, BR-011

---

## Epic 3: Maintaining Applications

### US-004 | Add a New Examination Application

**As a** Examination Administration user,
**I want to** start a new examination application,
**so that** candidates can be entered for exams.

**Priority:** P0 -- Must Have | **Confidence:** Medium (detail program not staged)

#### Acceptance Criteria

- Given I press Cmd09 (Add Record): the program sets the add flag and calls the detail
  program (SXM525) in add mode -- no additional store authority is required (unlike the
  candidate master module).
- Given the detail program returns: the screen fields are refreshed and the add flag is
  cleared.
- Given the internal maintenance rules inside SXM525: Unable to determine from source
  code (SXM525 is not staged).

**Business Rules Covered:** BR-004, BR-009

### US-005 | Maintain an Existing Application (With Crestar Protection)

**As a** Examination Administration user,
**I want to** hand a located application to the maintenance detail program,
**so that** the application's record can be viewed and changed,
**and** I want Crestar-origin candidates protected from accidental changes here.

**Priority:** P0 -- Must Have | **Confidence:** Medium (detail program not staged)

#### Acceptance Criteria

- Given an application number is on the screen and the record exists: pressing Cmd07
  loads the candidate reference and type, resolves the name (Student Master for type
  '1', Exam Candidate file otherwise) and the type description, then calls SXM525.
- Given the linked candidate record carries candidate type 'C' (Crestar): maintenance
  is refused with "Candidate is from Crestar, not allowed to maintain record !" and the
  detail program is not called.
- Given SXM525 returns: this program refreshes the screen (name by type, type
  description) and clears the add flag and candidate sub-type; no file changes are made
  by SXM523 itself.
- Given the field-level rules inside SXM525 (what can be changed, validation, audit
  stamping): Unable to determine from source code (SXM525 is not staged).

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009, BR-010

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Detail program not staged | SXM525 performs all actual application maintenance; its rules cannot be documented from staging. | US-004, US-005 |
| View and search programs not staged | SXM537 (subjects-taken view) and SXM536 (application search) behaviours are documented from their call interfaces only. | US-002, US-003 |
| File definitions missing | SXMEAP, SSTMST, SXMCAN, GMGRD, TBLFLD definitions are not staged; full layouts are unknown. | US-002, US-005 |
| Crestar policy implicit | The 'C' block is a single-character sentinel; the business rule behind it should be confirmed. | US-005 |
| No add gate | Any authorised user can add applications (contrast with the candidate master module's store-150 gate). | US-004 |

---

## Considerations for Modernisation

1. Recover SXM525, SXM536, and SXM537 before migration -- without them the application
   data model and its rules are undocumented.
2. Recover SXMEAP, SSTMST, SXMCAN, GMGRD, and TBLFLD definitions (or rebuild from the
   live system).
3. State the Crestar policy explicitly and consider enforcing it at the data layer.
4. Unify the add-authority model with the candidate master module or document the
   difference.
5. Make the access level configurable instead of hardcoding MINLVL=1.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM523CL_Exam_Candidate_Application_Entry\ (SXM523CL.CLP, SXM523.RPG, SXM523FM.DSPF)*