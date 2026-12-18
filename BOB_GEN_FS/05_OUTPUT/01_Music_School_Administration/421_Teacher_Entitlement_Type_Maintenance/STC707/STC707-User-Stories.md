# Tchr Entitlement Type Entitlement
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Tchr Entitlement Type
Entitlement module. Each story is written in plain business language,
carries testable acceptance criteria, and references the business rules it
covers (BR-xxx, defined in `STC707-Business-Rules-Wiki.md`).

## Metadata

| Item | Value |
|---|---|
| Module | Tchr Entitlement Type Entitlement (S421) |
| Primary Program | STC707 |
| Controller | STC707CL |
| Screen title | Teacher Entitlement Type Maintenance |
| Menu | Not defined in staged source (Unable to determine from source code) |
| Access Level | School (SCH) group, minimum level 1 |
| Source Files | STC707CL.CLP, STC707.RPG, STC707FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access the module securely | US-001 |
| Epic 2: Find teachers and records | US-002, US-003 |
| Epic 3: Maintain entitlement periods | US-004, US-005 |
| Epic 4: Traceability | US-006 |

## How to Access This Module

The module is launched from the menu. The entry point is the controller
program STC707CL, which performs the authority check before opening Screen 1.
The user must be a School group user with access level at least 1.

## Epic 1: Access the module securely

### US-001 | Secure Access to Entitlement Type Maintenance
**As a** school administration user,
**I want to** be checked against the School user group before I can maintain
teacher entitlement types,
**So that** only authorised users can change entitlement data.

**Acceptance Criteria**
- [ ] The controller calls the School (SCH) authority check with minimum
      level 1 and program identifier STC707 before the screen opens.
- [ ] If the check does not return OK, the module terminates without showing
      the screen.
- [ ] The signed-on user number is available to the screen program so that
      it can record who made each update.

**Business Rules Covered:** BR-001

## Epic 2: Find teachers and records

### US-002 | Find a Teacher
**As a** school administration user,
**I want to** look up a teacher by the teacher search key (Cmd02) instead of
remembering the number,
**So that** I can work with the right teacher quickly.

**Acceptance Criteria**
- [ ] Cmd02 opens the teacher search program.
- [ ] When a teacher is returned, the teacher number is filled in and the
      alias name is displayed (blank when the teacher has no extension
      record).
- [ ] When no teacher is selected, the screen is unchanged.
- [ ] A keyed or found teacher is validated: the number must not be blank,
      must exist in the teacher master, and must not have a quit date.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-008

### US-003 | Find an Existing Entitlement Record
**As a** school administration user,
**I want to** search for an existing entitlement record (Cmd03) by teacher,
entitlement type and effective month,
**So that** I can open it for review and change its end month.

**Acceptance Criteria**
- [ ] Cmd03 opens the record search program with the current teacher number,
      entitlement type and effective month.
- [ ] When a record is found, Screen 2 opens showing the record and its
      audit trail.
- [ ] The roll-up / roll-down keys page to the previous / next entitlement
      record for the teacher and refresh the displayed teacher, type and
      effective month.

**Business Rules Covered:** BR-009, BR-011, BR-012

## Epic 3: Maintain entitlement periods

### US-004 | Request Creation of a New Entitlement Record
**As a** school administration user,
**I want to** key the teacher, entitlement type and effective month and use
the Add Rec key (Cmd09),
**So that** a new entitlement record is created for the teacher.

**Acceptance Criteria**
- [ ] Cmd09 invokes the add-record program, passing the signed-on user
      number.
- [ ] A blank teacher, a non-existent or quit teacher, a blank or invalid
      effective month, and a duplicate teacher/type/effective-month
      combination are each rejected with a specific error message and the
      screen is returned for correction.
- [ ] This module itself does not insert the record; creation is performed
      by the add-record program (source Not found -- its acceptance criteria
      cannot be stated from staged source).

**Business Rules Covered:** BR-002, BR-003, BR-006, BR-007, BR-010

### US-005 | Change the End Month of an Entitlement
**As a** school administration user,
**I want to** key a new End YYYYMM on Screen 2 and accept it (Cmd07),
**So that** the entitlement period ends in the month I specify.

**Acceptance Criteria**
- [ ] Only the End YYYYMM field is editable; teacher, entitlement type and
      effective month are display-only.
- [ ] A blank end month is stored as no end (zero).
- [ ] An end month that is not in a valid date format, outside the accepted
      year range, or earlier than the effective month is rejected with an
      error and the screen is returned.
- [ ] On acceptance the stored end date is the last day of the end month
      (February 28; 31-day months 31; April/June/September/November 30).
- [ ] The update changes only the end date and the update audit fields
      (date, time, user number); all other record data is preserved.

**Business Rules Covered:** BR-013, BR-014, BR-015, BR-016

## Epic 4: Traceability

### US-006 | See the Audit Trail of a Record
**As a** school administration user,
**I want to** see who created the record and who last updated it, with dates
and times,
**So that** I can trace the history of any entitlement change.

**Acceptance Criteria**
- [ ] Screen 2 displays the creating user number and name, creation date and
      time, and the updating user number and name, update date and time.
- [ ] User names are resolved from the school user master; a missing user
      record shows a blank name.
- [ ] Note: the audit fields are display-conditioned on indicator 51 which
      the program never resets, so their on-screen visibility is a known
      defect (see Known Gaps).

**Business Rules Covered:** BR-012

## Known Gaps and Business Risks

- STC717 (record search), STC733 (add record) and SGM532 (print report) are
  Not found in staging; their user-facing behaviour cannot be verified.
- The entitlement type (D/H) is not validated by this program despite the
  dedicated error message (see BR-005).
- The Screen 1 accept path is legacy: a non-duplicate key leads to a record
  load that cannot succeed, and the program has no insert path; the
  productive route is Cmd03 -> Screen 2 -> Cmd07.
- The duplicate-condition error message text reads "not exist", which is
  misleading to the user.

## Considerations for Modernisation

- Replace the two-screen CL/RPG flow with a single record-maintenance screen
  that supports create, edit and void in one place.
- Validate the entitlement type explicitly and show a correct duplicate
  message.
- Surface the audit trail consistently (fix the indicator-51 display
  condition) and consider a full change-history list rather than last-update
  fields only.
