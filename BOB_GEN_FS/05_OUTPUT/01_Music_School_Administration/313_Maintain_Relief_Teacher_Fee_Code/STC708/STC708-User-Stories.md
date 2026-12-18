# Maintain Relief Teacher Fee Code
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Maintain Relief Teacher Fee
Code module. Each story is written in plain business language, carries
testable acceptance criteria, and references the business rules it covers
(BR-xxx, defined in `STC708-Business-Rules-Wiki.md`).

## Metadata

| Item | Value |
|---|---|
| Module | Maintain Relief Teacher Fee Code (S313) |
| Primary Program | STC708 |
| Controller | STC708CL |
| Screen title | Maintain Relief Teacher Fee Code |
| Menu | Not defined in staged source (Unable to determine from source code) |
| Access Level | School (SCH) group, minimum level 1 |
| Source Files | STC708CL.CLP, STC708.RPG, STC708FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access the module securely | US-001 |
| Epic 2: Find the right record | US-002, US-003 |
| Epic 3: Validate and open maintenance | US-004, US-005 |

## How to Access This Module

The module is launched from the menu. The entry point is the controller
program STC708CL, which performs the authority check before opening the
screen. The user must be a School group user with access level at least 1.

## Epic 1: Access the module securely

### US-001 | Secure Access to Relief Teacher Fee Code Maintenance
**As a** school administration user,
**I want to** be checked against the School user group before I can work
with relief teacher fee codes,
**So that** only authorised users can reach fee-code maintenance.

**Acceptance Criteria**
- [ ] The controller calls the School (SCH) authority check with minimum
      level 1 and program identifier STC708 before the screen opens.
- [ ] If the check does not return OK, the module terminates without showing
      the screen.
- [ ] The signed-on user number is forwarded to the maintenance program
      whenever a selection is accepted.

**Business Rules Covered:** BR-001

## Epic 2: Find the right record

### US-002 | Find the Teacher and the Course
**As a** school administration user,
**I want to** use the teacher search (Cmd04) and course search (Cmd06) keys
instead of typing numbers and codes,
**So that** I can quickly identify the teacher-course combination whose fee
code I need.

**Acceptance Criteria**
- [ ] Cmd04 opens the teacher search program and fills the Teacher Number.
- [ ] Cmd06 opens the course search program; the returned course number is
      displayed and the course description is resolved from the course code
      table.
- [ ] The teacher display name is assembled from the teacher master name
      fields.

**Business Rules Covered:** BR-002, BR-003, BR-009, BR-010

### US-003 | Find an Existing Fee Code Record
**As a** school administration user,
**I want to** search for an existing fee-code record (Cmd03) or page
through records with the roll-up/roll-down keys,
**So that** I can open any record for maintenance without typing every
field.

**Acceptance Criteria**
- [ ] Cmd03 opens the fee-code record search; when a record is returned the
      maintenance program opens directly.
- [ ] Roll-up positions to the first record and roll-down to the next
      record, displaying teacher, course, course type, effective date,
      teacher name, course name, course code and type description.
- [ ] A search that finds nothing clears the teacher field and returns to
      the screen.

**Business Rules Covered:** BR-008, BR-014

## Epic 3: Validate and open maintenance

### US-004 | Validate the Selection Before Maintenance
**As a** school administration user,
**I want to** be told immediately when the teacher, course, course type or
effective date I entered is wrong,
**So that** I never open maintenance against invalid data.

**Acceptance Criteria**
- [ ] A zero teacher number is rejected ("Teacher Number cannot be zero !").
- [ ] A teacher number that does not exist is rejected ("Teacher not exist,
      please check !").
- [ ] A blank course short name is rejected, and one that is not in the
      course code table is rejected with its specific message.
- [ ] A blank course type is rejected; a type not in the active SGUTYP
      table is rejected; "?" substitutes the table default and its
      description is displayed.
- [ ] A blank effective date is rejected, and an invalid date is rejected.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005, BR-006

### US-005 | Open the Fee Code Maintenance Screen
**As a** school administration user,
**I want to** accept a valid selection (Cmd07) and be taken to the fee-code
maintenance screen for that record,
**So that** I can maintain the relief teacher fee code.

**Acceptance Criteria**
- [ ] Acceptance requires that the fee-code record already exists for the
      (teacher, course, type, effective date) combination; otherwise
      "Teacher Fee Code not exist, please check !" is shown.
- [ ] The maintenance program receives the user number, teacher, course
      number, course type, effective date and a blank add flag.
- [ ] After the maintenance program returns, the screen fields are cleared
      for the next selection.
- [ ] New records cannot be added from this screen (the Add command was
      removed in 07104); they are created from the fee-code maintenance
      program.

**Business Rules Covered:** BR-007, BR-011, BR-012

## Known Gaps and Business Risks

- STC709 (maintenance program) and STC710 (record search) are Not found in
  staging; the actual fee-code editing behaviour cannot be verified.
- This module opens the fee-code file read-only; all data changes happen
  inside STC709.
- The print listing is a commented-out stub (no command key), so no report
  can be produced from this screen.

## Considerations for Modernisation

- Merge selection and maintenance into one screen with create/edit support.
- Add a searchable record listing (replacing roll-up/roll-down and the
  removed print).
- Consolidate the course code and course number into one searchable field.
