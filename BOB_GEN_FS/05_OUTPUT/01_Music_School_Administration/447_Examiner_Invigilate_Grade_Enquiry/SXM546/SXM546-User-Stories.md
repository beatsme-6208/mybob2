# Examiner Invigilate Grade Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Examiner Invigilate
Grade Enquiry module (S447, SXM546CL / SXM546) from the perspective of the people who
use it. Stories are written in plain business language, grouped by theme. Acceptance
criteria are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Examiner Invigilate Grade Enquiry (S447) |
| Primary Program | SXM546 |
| Controller | SXM546CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users, Education department users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM546CL.CLP, SXM546.RPG, SXM546FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Opening the enquiry |
| Epic 2: Finding and Reviewing Assignments | US-002, US-003, US-004 | Browsing, positioning, and detail viewing |
| Epic 3: Integration | US-005 | Returning a selection to a calling program |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM546CL |

---

## Epic 1: Access and Launch

### US-001 | Open the Enquiry

**As a** Examination Administration user,
**I want to** open the Examiner Invigilate Grade Enquiry from the menu,
**so that** I can review which exam grades each examiner is registered to invigilate.

**Priority:** P0 -- Must Have | **Confidence:** High (for the launch); the controller
performs no authorisation check (see Known Gaps).

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM546CL, then SXM546 is called
  with the sentinel Examiner Id 99999999, the search fields start empty, the list is
  positioned at the beginning, and the 'X - Select Grade' key is hidden.
- Given the screen opens: the title reads "Search For Examiner Invigilate Grade", with a
  "Start at Examiner Id" entry field (with the resolved examiner name beside it) and a
  "Sel all/active/inactive" status field.
- Given the controller: no School User (SGM580) check is performed; access depends on
  the menu and IBM i object authority.

**Business Rules Covered:** BR-001, BR-002

---

## Epic 2: Finding and Reviewing Assignments

### US-002 | Browse Invigilate Grade Assignments with Status Filtering

**As a** Examination Administration user,
**I want to** page through invigilate grade assignments and filter them by record status,
**so that** I can review current and expired examiner assignments separately.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed: each row shows the Examiner Id, the Examiner's Teacher/
  Examiner Number, the entity Type, the Grade name and Description, the Effective Date,
  and the End Date (DD/MM/YYYY).
- Given I enter status A and press Enter: only assignments that are not expired are
  shown (rows with an End Date earlier than today are hidden; rows without an End Date
  are shown).
- Given I enter status I and press Enter: only expired assignments (End Date set and
  earlier than today) are shown.
- Given I leave the status blank and press Enter: all assignments are shown.
- Given I enter any other status value: the message "Please enter valid status code."
  is shown and the list is not reloaded.
- Given I press the Roll-Up key: the next page of up to 12 rows is loaded.
- Given a reference record (examiner, teacher, non-teacher, or grade) is missing while
  browsing: the affected name/description fields are left blank and no error is shown.

**Business Rules Covered:** BR-004, BR-005, BR-007, BR-008

### US-003 | Position the List at a Specific Examiner

**As a** Examination Administration user,
**I want to** start the list at a specific Examiner Id, either by typing it or by using
the examiner search,
**so that** I can quickly find one examiner's assignments in a long list.

**Priority:** P1 -- Should Have | **Confidence:** High (for direct entry); Medium (the
search program SXM543CL is not staged)

#### Acceptance Criteria

- Given I type an Examiner Id and press Enter (or Cmd02 returns to the screen): the list
  is positioned at that examiner's first assignment and the examiner's name is displayed
  beside the search field.
- Given I press Cmd02 (Examiner): the examiner search program (SXM543CL) opens.
- Given I pick an examiner in the search: the list is repositioned at that examiner.
- Given I cancel the search: the screen is simply redisplayed with the previous state.
- Given the search layout and criteria of SXM543CL: Unable to determine from source code
  (program not staged).

**Business Rules Covered:** BR-006, BR-007

### US-004 | View the Detail of One Assignment

**As a** Examination Administration user,
**I want to** open a full detail view of one invigilate grade assignment,
**so that** I can see the grade description, the examiner type description, and who
last updated the record.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I type 'I' in the Sel column of a row and press Enter: the Examiner Invigilate
  Grade Details screen (SCRN4) opens.
- Given the detail screen: it shows the Examiner Id and name, the Teacher Number and
  Teacher Type (with the type description from the STCTTY business table), the
  Invigilate Grade (number, name, description), the Effective Date and End Date, and the
  Last Updated By (user name), Date, and Time.
- Given I press Cmd01 on the detail screen: I return to the list screen.

**Business Rules Covered:** BR-009, BR-011

---

## Epic 3: Integration

### US-005 | Return a Selected Assignment to a Calling Program

**As a** Maintenance-program user (indirect),
**I want to** pick an invigilate grade row so the calling program receives the Examiner
Id, Grade Number, and Effective Date,
**so that** the calling maintenance screen can continue with the picked assignment.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium (the calling program is not
identified in the staged source)

#### Acceptance Criteria

- Given the program was called with real (non-sentinel) values so the 'X - Select Grade'
  key is shown, and I type 'X' on a row: the program copies that row's Examiner Id,
  Grade Number, and Effective Date into its parameter fields and ends.
- Given the menu path (sentinel start): the 'X' key is hidden and this path cannot be
  triggered.
- Given the identity of the calling maintenance program: Unable to determine from source
  code (no caller is staged).

**Business Rules Covered:** BR-002, BR-010

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authorisation gate | The controller performs no user check; any user who can reach the menu can open the module. | US-001 |
| Search program missing | SXM543CL is not staged; the examiner search cannot be documented or rebuilt from staging. | US-003 |
| File definitions missing | SXMIVG, SXMENR, SGMGRD, SXMTCH definitions are not staged; full layouts are unknown. | US-002, US-004 |
| Effective date not filtered | "Active" hides only expired rows; future-effective assignments are shown under both filters. | US-002 |
| Parameter mismatch | The controller passes 2 of 3 declared parameters (Start Date has no controller value). | US-001, US-005 |

---

## Considerations for Modernisation

1. Add an SGM580-style authorisation gate consistent with sibling exam modules.
2. Align the controller's CALL parameters with the program's declared parameter list.
3. Review the active/inactive filter to include the effective date.
4. Recover SXM543CL and the missing file definitions before migration.
5. Replace shared utilities (DAT507, DAT508, ARR004, TBLF03, TBLF04) with native
   equivalents.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM546_Examiner_Invigilate_Grade_Enquiry\ (SXM546CL.CLP, SXM546.RPG, SXM546FM.DSPF)*