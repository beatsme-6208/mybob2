# Maintain CourseUnit AddnInfo-Lessn
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the Maintain CourseUnit
AddnInfo-Lessn module. Each story is written in plain business language,
carries testable acceptance criteria, and references the business rules it
covers (BR-xxx, defined in `SGM518-Business-Rules-Wiki.md`).

## Metadata

| Item | Value |
|---|---|
| Module | Maintain CourseUnit AddnInfo-Lessn (S314) |
| Primary Program | SGM518 |
| Controller | SGM518CL |
| Screen title | Maintain Course Unit Additional -Info |
| Menu | Not defined in staged source (Unable to determine from source code) |
| Access Level | School (SCH) group, minimum level 1 |
| Source Files | SGM518CL.CLP, SGM518.RPG, SGM518FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access the module securely | US-001 |
| Epic 2: Find the course unit | US-002 |
| Epic 3: Maintain lessons per month | US-003 |
| Epic 4: Traceability | US-004 |

## How to Access This Module

The module is launched from the menu. The entry point is the controller
program SGM518CL, which performs the authority check before opening
Screen 1. The user must be a School group user with access level at least
1.

## Epic 1: Access the module securely

### US-001 | Secure Access to Course Unit Additional Info Maintenance
**As a** school administration user,
**I want to** be checked against the School user group before I can
maintain course unit additional information,
**So that** only authorised users can change lessons-per-month data.

**Acceptance Criteria**
- [ ] The controller calls the School (SCH) authority check with minimum
      level 1 and program identifier SGM518 before the screen opens.
- [ ] If the check does not return OK, the module terminates without
      showing the screen.
- [ ] The signed-on user number is recorded as the creating/updating user
      on every write.

**Business Rules Covered:** BR-001

## Epic 2: Find the course unit

### US-002 | Find the Course Unit
**As a** school administration user,
**I want to** type a course unit short name or use the search keys (Cmd02
by number, Cmd03 by short name) or the roll-up/roll-down keys,
**So that** I can reach the course unit whose additional information I
need to maintain.

**Acceptance Criteria**
- [ ] A blank course unit code is rejected ("Course Unit Code must not be
      blank !").
- [ ] A course unit code that is not in the course unit list is rejected
      ("Course Unit Code is not exist !") and the number/description are
      cleared.
- [ ] Cmd02 opens the search-by-number program; Cmd03 opens the
      search-by-short-name program; a found unit goes straight to
      Screen 2.
- [ ] The roll keys page the course unit list and display the short name,
      number and description.

**Business Rules Covered:** BR-004, BR-005, BR-006, BR-007, BR-008

## Epic 3: Maintain lessons per month

### US-003 | Maintain the Lessons-per-Month Value
**As a** school administration user,
**I want to** set the No Of Lesson/Month for a course unit within the
allowed limit and accept it (Cmd07),
**So that** the monthly lesson expectation for the course unit is kept
current.

**Acceptance Criteria**
- [ ] Screen 2 shows the existing lessons-per-month value (or zero when no
      record exists yet).
- [ ] A zero lessons value is rejected ("No Of Lesson/Month must not be
      BLANK !").
- [ ] A value above the maximum allowed (system option 8430, displayed on
      screen) is rejected.
- [ ] When a record already exists, only the lessons value and the update
      audit (date, time, user) are changed; the creation audit is
      preserved.
- [ ] When no record exists, one is created with the lessons value, the
      age-from and age-to fields zeroed, and both creation and update
      audit fields set to the current date/time and the signed-on user.

**Business Rules Covered:** BR-003, BR-009, BR-010, BR-012, BR-013

## Epic 4: Traceability

### US-004 | See the Audit Trail of the Record
**As a** school administration user,
**I want to** see who created the record and who last updated it, with
dates and times,
**So that** I can trace the history of lessons-per-month changes.

**Acceptance Criteria**
- [ ] Screen 2 displays the created-by user number and name, created date
      and time, and the updated-by user number and name, update date and
      time.
- [ ] User names are resolved from the school user master.
- [ ] For a newly created record, both audit blocks show the same user,
      date and time.

**Business Rules Covered:** BR-009, BR-012, BR-013

## Known Gaps and Business Risks

- SGM551 (search by number) and SGM519 (search by short name) are Not found
  in staging; their user-facing behaviour cannot be verified.
- The minimum-lesson check was removed in 24014; the "Minimum Lesson
  Allowed" shown on screen is always zero and error 5 is unreachable.
- Screen 1's command-key text mislabels the accept key as "Cmd 01" (it is
  Cmd07).

## Considerations for Modernisation

- Single searchable course unit field replacing the two search programs.
- Remove or restore the dead minimum-lesson limit display.
- Fix the mislabelled Screen 1 accept key.
