# Teacher Leave Application (Hour)
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Leave
Application (Hour) module (STC705CL/STC705) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

Scope note: the module is a five-stage workflow (STC705, STC706, STC713, STC711, STC712).
Only stage 1 (STC705) and the controller (STC705CL) are available in the staged source.
Stages 2 to 5 are covered only where the controller's parameter passing proves the
behaviour; everything else is marked "Unable to determine from source code".

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Leave Application (Hour) (S425) |
| Primary Program | STC705 |
| Controller | STC705CL |
| Menu | Music School Administration -- Teacher Leave |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='STC705') |
| Source Files | STC705CL.CLP, STC705.RPG, STC705FM.DSPF |
| Business Area | Music School Administration |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Starting the Application | US-002, US-003, US-004, US-005 | Choosing the teacher, the hourly leave type, and the guard rails |
| Epic 3: Driving the Multi-Stage Workflow | US-006, US-007 | Moving through stages 2-5, cancelling and cleaning up |

---

## How to Access This Module

This module is accessed from the Teacher Leave area of the Music School Administration
menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave | Teacher Leave Application (Hour) | STC705CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to Teacher Leave Application (Hour)

**As a** school administrator,
**I want to** be sure that only authorised school staff can open the Teacher Leave
Application (Hour) module,
**so that** teacher leave records are protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the registered School Users, then only users with a School User account and the
  required access level (minimum 1) for program 'STC705' are allowed in.
- Given an authorised user passes the check, the teacher/leave-type selection screen opens
  and the user can proceed.
- Given an unauthorised user attempts to open the module, the screen never appears and the
  user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level 1)

#### User Interface

No screen is presented during the access check. (green-screen title: 'Teacher Leave
Application (Hourly)', DDS record format: SCRN1)

---

## Epic 2: Starting the Application

---

### US-002 | Pick the Teacher for the Leave Application

**As a** school administrator,
**I want to** select the teacher who will be on leave -- by typing the teacher number or
searching --
**so that** the application is recorded against the right person.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the teacher number: I can type it and the screen shows the teacher's name,
  assembled from the teacher master.
- Given I do not know the number: I press Cmd02, a teacher search popup opens, and
  selecting a teacher fills in the number and shows the name.
- Given I select "cancel" in the search: the screen simply re-displays with my entry
  unchanged.
- Given I press Cmd07 (Accept) with no teacher number: the error "Teacher# cannot be
  BLANK." is shown.
- Given the teacher number is not in the teacher master: the error "Teacher Record not
  exist, please check." is shown.

**Business Rules Covered:** BR-005 (teacher not blank), BR-006 (teacher must exist),
BR-014 (name assembled from teacher master)

#### User Interface

**Screen:** Teacher Leave Application (Hourly) (DDS record format: SCRN1). Teacher# entry
field on row 8 (yellow, editable); teacher name shown beside it. Cmd 02 = SrchTeacher,
Cmd 01 = Return, Cmd 07 = Accept.

---

### US-003 | Pick a Valid Hourly Leave Type

**As a** school administrator,
**I want to** choose the leave type from the approved list of leave types,
**so that** I only ever apply a leave type that exists, is active, and is measured in
hours.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03: a leave type search opens; selecting a type fills the 2-character
  leave type and shows its description in blue.
- Given I leave the leave type blank and press Cmd07: the error "Leave Type must not be
  BLANK." is shown.
- Given I use a leave type that is not in the leave type table: the error "Invalid
  Entitlement Type entered." is shown.
- Given I use a leave type whose status is not active: the error "Leave type is not
  active.Not allow to apply." is shown.
- Given I use a leave type whose unit is not hours (for example days): the error "Leave
  type must be HOURLY." is shown and I must use the daily leave module instead.

**Business Rules Covered:** BR-007 (type not blank), BR-008 (type must exist), BR-009
(type must be active), BR-010 (type must be hourly)

#### User Interface

**Screen:** SCRN1. Leave Type entry field on row 10 (turquoise, editable); description
shown beside it. Cmd 03 = Srch Leave Type.

---

### US-004 | Be Stopped When the Teacher Cannot Apply

**As a** school administrator,
**I want to** be stopped at the first screen if the teacher has no leave entitlement set
up,
**so that** I do not waste time entering leave details for a teacher who cannot take
leave.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the teacher has no entitlement master setup record: the error "Teacher Leave
  Entitlement Record not SETUP, please check." is shown and the application cannot start.
- Given the teacher has no entitlement record for the chosen leave type: the error
  "Teacher Leave Entitlement Record not exist, please check." is shown.
- Given the teacher is valid: no error is shown and (on Cmd07) the workflow moves to the
  leave period stage.

**Business Rules Covered:** BR-011 (entitlement master required), BR-012 (entitlement
record for the leave type required)

#### User Interface

Errors appear on row 20 of SCRN1 in red.

---

### US-005 | Be Stopped When a Same-Type Leave Is Already Pending

**As a** school administrator,
**I want to** be prevented from creating a second hourly leave application for a teacher
who already has one of the same leave type waiting for approval at my school,
**so that** approvers do not receive duplicate overlapping requests.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the teacher has an existing application of the SAME leave type with at least one
  detail still in "Waiting" status at my default school: the error "Teacher has Leave
  Pending for Approval in your school." is shown and the new application cannot proceed.
- Given the teacher's existing application is already voided: the new application is NOT
  blocked.
- Given the pending application belongs to another school (not my default school): the new
  application is NOT blocked (the check is scoped to the user's default school).
- Given there is no pending application: the check passes silently.

**Business Rules Covered:** BR-013 (pending same-type leave at user's default school
blocks new application)

#### User Interface

Error appears on row 20 of SCRN1 in red.

---

## Epic 3: Driving the Multi-Stage Workflow

---

### US-006 | Continue the Application Through the Later Stages

**As a** school administrator,
**I want to** continue from the teacher/leave-type screen into the leave period and hours
entry, and then through the remaining stages of the application,
**so that** the whole application is completed in one session.

**Priority:** P0 -- Must Have | **Confidence:** Medium (stages 2-5 not in staged source)

#### Acceptance Criteria

- Given stage 1 is accepted (Cmd07 with all validations passing): the controller creates
  session work files and opens stage 2 (STC706), which receives the teacher number, leave
  type, and is expected to return a class unit flag, leave start date, leave end date, fee
  time (hours), remarks, and the entitlement year-month.
- Given stage 2 completes: stage 3 (STC713) opens with the same working data.
- Given stage 3 completes: stage 4 (STC711) opens with the same working data.
- Given stage 4 completes: stage 5 (STC712) runs as the final stage.
- The detailed screens, validations, and database writes of stages 2 to 5: Unable to
  determine from source code.

**Business Rules Covered:** BR-003 (five-stage workflow), BR-004 (session work files)

#### User Interface

Stage 1 screen (SCRN1) hands control to stage 2 after Cmd07. Subsequent screens are not
documented because STC706/STC713/STC711/STC712 sources are not staged.

---

### US-007 | Cancel or Step Back Without Leaving Half-Used Temporary Data

**As a** school administrator,
**I want** that when I cancel a later stage I go back one stage, and when I quit from
stage 1 the session is cleaned up,
**so that** no temporary session data is left behind for another user's application.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I cancel from stage 2: all session work file members are removed and I am returned
  to stage 1 (teacher/leave type screen).
- Given I cancel from stage 3: I am returned to stage 2.
- Given I cancel from stage 4: I am returned to stage 3.
- Given I complete the full workflow (stage 5 finishes): all session work file members are
  removed and the module ends.
- Given I press Cmd01 on stage 1: the whole module ends.

**Business Rules Covered:** BR-003 (roll-back), BR-004 (work file cleanup)

#### User Interface

No confirmation prompts are shown for the step-back behaviour.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Stages 2 to 5 not in staged source | STC706, STC713, STC711, STC712 are not available. Their screens, validations, and the records they create are unknown. The business outcome of a completed application (which records are written, what triggers payroll) is "Unable to determine from source code". | US-006 |
| Session work files undocumented | WRKTML/WRKREG and their logicals have no staged definitions; the data carried between stages cannot be fully documented. | US-006, US-007 |
| Pending guard is school-scoped | The duplicate-leave block only covers the signed-in user's default school. | US-005 |
| Teacher quit-date check removed from stage 1 | The "Teacher is no longer ACTIVE." message exists but its check is commented out; a later stage may re-apply it (unknown). | US-002 |
| Minimum access level hardcoded | Set in the controller source; changing it needs a code change. | US-001 |
| Leave type search program not staged | STC841 (Cmd03 popup) is not in the staged source; its exact search fields are undocumented. | US-003 |

---

## Considerations for Modernisation

1. **Source the missing stage programs** (STC706, STC713, STC711, STC712, STC841) before
   any re-implementation; stage 1 alone does not complete an application.
2. **Replace CLP-managed work-file members** with a structured session object or
   database-managed temporary storage with automatic cleanup.
3. **Broaden the duplicate-leave guard** to all schools and to date overlap, not just
   same-leave-type at the user's default school.
4. **Centralise active-teacher validation** so the quit-date check runs in exactly one
   place for all leave modules.
5. **Unify hourly and daily leave entry** behind one screen that branches on the leave
   type's unit of measure.
6. **Make the minimum access level configurable** rather than hardcoded in the
   controller.
7. **Use native date handling** instead of the external DAT508/DAT507 utilities.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC705_Teacher_Leave_Application_Hour\STC705FM.DSPF*
