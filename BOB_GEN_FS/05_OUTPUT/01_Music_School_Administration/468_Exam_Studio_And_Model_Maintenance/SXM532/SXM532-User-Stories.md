# Exam Studio & Model Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Exam Studio & Model
Maintenance module (S468, SXM532CL / SXM532) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme. Acceptance
criteria are traceable to the staged source code.

---

## Metadata

| Field | Value |
|---|---|
| Module | Exam Studio & Model Maintenance (S468) |
| Primary Program | SXM532 |
| Controller | SXM532CL |
| Menu | Music School Administration -- Examination (option number not confirmed from source) |
| Business Area | Music School Administration -- Examination |
| Primary Users | Examination administration users maintaining studio instrument availability |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SXM532CL.CLP, SXM532.RPG, SXM532FM.DSPF (staged) |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Launch | US-001 | Secure entry via the School User check and store scoping |
| Epic 2: Finding Availability Records | US-002 | Search screens, base search, roll-key browsing |
| Epic 3: Maintaining Availability Records | US-003, US-004, US-005 | Add, change, and delete with validation and audit |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Examination | (option number not confirmed from source) | SXM532CL |

---

## Epic 1: Access and Launch

### US-001 | Secure Access to Exam Studio & Model Maintenance

**As a** Examination Administration user,
**I want to** have my School User registration verified and my store scope applied
before the maintenance screen opens,
**so that** only authorised users can change studio instrument availability data for
their school.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the menu option, when the system runs SXM532CL, then the controller
  retrieves my user profile and calls the School User authentication check (SGM580) with
  program name 'SXM532' and minimum access level 1.
- Given my registration passes (result 'OK'), then SXM532 is called with my user number
  and my authorised store number, and the search screen (SCRN1) opens with that store
  pre-set (its short description shown).
- Given my registration fails, then the program ends silently and I return to the menu
  with no screen shown.
- Given I later key or load a different store number, then the school access check
  (SGM527) must return 'Y' before the screen accepts the store; otherwise the message
  "You are not authorised to access this school." is shown.
- Given the access level: it is hardcoded at 1 in the controller; changing it requires a
  source change.

**Business Rules Covered:** BR-001, BR-002

---

## Epic 2: Finding Availability Records

### US-002 | Locate a Studio-Model Availability Record

**As a** Examination Administration user,
**I want to** find the availability record I want to work on using several helpers,
**so that** I can reach it without knowing exact file keys.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a Store/School number, Studio number, Instrument Type, and Instrument
  Model on the search screen and press Cmd07 (Accept): the program validates the
  identity keys (store exists, studio exists in the school, type resolves, model not
  blank) and requires the record to exist; on success the detail screen opens in change
  mode.
- Given I press Cmd02: the Store-Studio-Model search screen (SXM533) opens; picking a
  combination returns the store, studio, type, and model keys -- the record is loaded
  onto the detail screen; a combination that does not exist in the availability file
  shows "Instrument Model does not exist, please check !"; cancelling returns me to the
  search screen.
- Given I press Cmd03: the Studio Master search (SRM504) opens; picking a store/studio
  fills the store (and studio, on the detail screen) after the school access check.
- Given I press Cmd04: the Base Classification search (SGM539) opens for the current
  instrument type; picking a base fills the Instrument Base field with the base name.
- Given I press the Roll up or Roll down key: the search screen steps to the first /
  previous / next / last availability record in file order, wrapping at the ends, and
  shows that record's keys with store, studio, and base descriptions resolved.
- Given the record I loaded has been deleted by someone else while I held the screen:
  a message box warns "Determine who is using the record before pressing Cmd 05";
  command '1' returns me to the search screen.

**Business Rules Covered:** BR-002, BR-004, BR-005, BR-006, BR-007, BR-008, BR-012

---

## Epic 3: Maintaining Availability Records

### US-003 | Add a New Studio-Model Availability Record

**As a** Examination Administration user,
**I want to** register a new instrument model as available in a studio,
**so that** exam scheduling can use it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 on the search screen: all fields (keys, description, status,
  audit) are cleared and the detail screen opens in Add mode with the identity fields
  (store, studio, type, model) enterable.
- Given I complete the fields and press Cmd07 (Accept): the program validates store
  existence, studio existence in the school, instrument type via base classification,
  and model entry (messages 1-7), and the record status must be 'A' or 'I' (message
  11).
- Given Add mode: the school access check (SGM527) runs again for the target store; if
  it does not return 'Y', the add is refused with "You're not authorised to <ADD>
  record for this school !".
- Given the save succeeds and no record exists for the four-part key: a new record is
  written with all key fields plus Created By/Date/Time and Updated By/Date/Time
  stamps; the add flag is cleared and the program returns to the search screen.

**Business Rules Covered:** BR-002, BR-003, BR-007, BR-009, BR-010, BR-015

### US-004 | Change a Record's Description and Status

**As a** Examination Administration user,
**I want to** update the description or activate/deactivate an availability record,
**so that** the studio instrument list stays current.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a record is loaded in change mode: the Store/School, Studio, Instrument Type,
  and Instrument Model fields are protected (identity cannot be changed); only the
  Instrument Description and Record Status are enterable.
- Given I change values and press Cmd07 (Accept): the program re-validates the identity
  keys and the status value, then UPDATES the record -- description and status only --
  stamping Updated By with my user number, Updated Date with the current system date,
  and Updated Time with the current system time.
- Given the status I keyed is neither 'A' nor 'I': the message "Please key in only 'A'
  or 'I' !" is shown and nothing is saved.
- Given any validation fails: an error message is shown and the record is not saved.

**Business Rules Covered:** BR-007, BR-009, BR-010, BR-013, BR-015

### US-005 | Delete a Studio-Model Availability Record

**As a** Examination Administration user,
**I want to** remove an availability record that is no longer valid,
**so that** it no longer appears as bookable for exams.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given an existing record is loaded (change mode): the detail screen offers Cmd24
  (Delete).
- Given I press Cmd24: the program chains the availability file on the four-part key and
  deletes the record when found, then returns to the search screen.
- Given Add mode (no record loaded): the delete key is not processed and nothing is
  deleted.
- Given another user deletes the record while I hold the screen: my next Cmd07 shows the
  record-gone warning message box (BR-012).

**Business Rules Covered:** BR-011, BR-012

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| File definitions missing | SXMSTD, TBLSTR, SGMSTD, SGMBSE definitions are not staged; full layouts are unknown. | US-002, US-003, US-004 |
| SXM533 search not staged | The Cmd02 search screen behaviour cannot be verified beyond its call interface. | US-002 |
| Duplicate-add check removed (2007) | Uniqueness of the store+studio+type+model key relies on the save-time chain logic only. | US-003 |
| Identity fields locked in change mode | Correcting a mistyped key requires delete + re-add. | US-004, US-005 |
| Legacy warning text | The record-gone warning references Cmd05, which no screen defines. | US-002 |

---

## Considerations for Modernisation

1. Recover SXMSTD, TBLSTR, SGMSTD, and SGMBSE definitions before migration.
2. Recover or replace the SXM533 search program.
3. Reinstate duplicate-key protection as a database constraint.
4. Make identity corrections explicit (controlled key change) instead of
   delete + re-add.
5. Make the access level configurable instead of hardcoding MINLVL=1.
6. Clean legacy artifacts (unused ERR,12 text, Cmd05 reference, UNLCK without lock,
   unused indicator 33).

---

*Document standard: Business View v2 | Source session: December 2026*
*Source: 01_SOURCE_FILE\SXM532_Exam_Studio_And_Model_Maintenance\ (SXM532CL.CLP, SXM532.RPG, SXM532FM.DSPF)*