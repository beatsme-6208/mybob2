# Add Exceptional Class To Leave Application
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Add
Exceptional Class To Leave Application module (STC743CL / STC743) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

Scope note: the module is a two-stage chain -- STC743 (identify the
application and validate the class to add) and STC744 (perform the add). Only
STC743 and its controller are available in the staged source; STC744's
behaviour is documented only through its call signature, and everything beyond
validation is stated as "Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Add Exceptional Class To Leave Application |
| Primary Program | STC743 (stage 1 of a two-program chain) |
| Controller | STC743CL |
| Menu | Music School Administration -- Teacher Leave |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='STC743') |
| Source Files | STC743CL.CLP (53 lines), STC743.RPG (573 lines), STC743FM.DSPF (126 lines) |
| Business Area | Music School Administration |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Application Review | US-002, US-003, US-005 | Identifying the application and checking entitlements |
| Epic 3: Adding the Class | US-004, US-006 | Validating and handing over the exceptional class |

---

## How to Access This Module

This module is accessed from the Teacher Leave area of the Music School
Administration menu. The screen title is "Add Exceptional Class To Leave
Batch".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave | Add Exceptional Class To Leave Batch | STC743CL |

---

## Epic 1: Access and Security

---

### US-001 | Access the Module as an Authorised School User

**As a** school administrator,
**I want to** be sure that only authorised school staff can open the Add
Exceptional Class To Leave Batch module,
**so that** existing leave applications cannot be extended by unauthorised
users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's
  identity against the registered School Users, then only users with a School
  User account and the required access level (minimum 1) for program 'STC743'
  are allowed in.
- Given an authorised user passes the check, the entry screen opens.
- Given an unauthorised user attempts to open the module, the screen never
  appears and the user is returned to the previous menu without an error
  message.

**Business Rules Covered:** BR-001 (access check required)

#### User Interface

No screen is presented during the access check. The screen title is 'Add
Exceptional Class To Leave Batch' (DDS record format: SCRN1).

---

## Epic 2: Application Review

---

### US-002 | Identify the Leave Application to Extend

**As a** school administrator,
**I want to** enter or search the leave application number I want to extend,
and see the application's key facts on screen,
**so that** I am sure I am modifying the right application.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02, the leave application search opens (STC720); selecting
  an application fills the Leave Application# field.
- Given the application number exists, the screen shows: the teacher on leave
  (name assembled from the teacher master), the leave type and its description
  (from the leave type master), the leave period (Taken From / To), the
  application remarks, and the creator's name (resolved from the school user
  master).
- Given the number is blank, the screen shows "Leave Application# must not be
  BLANK." with the field highlighted.
- Given the number does not exist, the screen shows "Leave Application# is not
  exist, please check."
- Given the application is voided (status 'V'), the screen shows "Leave
  Application is Voided, please check."
- Given the application is completed (status 'C'), the screen shows "ADD class
  is Not allowed for the LeaveApplication completed." (checked on the first
  validation pass).
- Given the application's end date is earlier than the earliest allowed
  backdate (today minus the system option "DayBckWrd"), the screen shows
  "Leave application date can not < dd/mm/yyyy." with the computed earliest
  date.

**Business Rules Covered:** BR-002 (application must exist), BR-003 (status
gates), BR-007 (backdate limit)

#### User Interface

**Screen:** Add Exceptional Class To Leave Batch (SCRN1). Leave Application#
entry field (turquoise, zero-suppress, highlighted on error, row 4); Teacher#
and name output (row 5); Leave Type and description output (row 6); Leave
Taken From / To output (row 7); Leave Remarks output (row 8); error line row
20 (red).

---

### US-003 | Review the Teacher's Leave Entitlement Balances on Screen

**As a** school administrator,
**I want** to see the teacher's entitlement position (forwarded/adjusted,
entitled, utilised, pending, balance, balance allowed to apply) while I am
adding a class,
**so that** I do not push the application beyond what the teacher is entitled
to.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the application's leave type is not 'LV' (no-pay) and its day/hour
  flag is 'D', the system locates the teacher's entitlement record for the
  entitlement period covering the derived leave year-month (July-June
  entitlement year derived from the application end date) and displays:
  Forward/Adj (course-fee deduction + adjustment), Leave Entitled, Utilised,
  Pending, Leave Balance (Forward/Adj + Entitled - Utilised) "As at" the
  period end, and Bal Alw To Apply (balance + adjustment - pending).
- Given no entitlement period covers the derived year-month, the screen shows
  "Leave entitlement master for current period not found."
- Given Bal Alw To Apply is below 0.5 hours, the screen shows "Teacher has
  less than 0.5 hrs.Not allow to apply."
- Given the leave type is 'LV' (no-pay leave), the balance panel check is
  skipped entirely (no entitlement gate for no-pay leave).

**Business Rules Covered:** BR-004 (balance gate), BR-005 (year-month
derivation), BR-006 (entitlement panel)

#### User Interface

Entitlement panel, screen rows 10-18: Forward/Adj.....: (green), Leave
Entitled..: and For Yr/Mth: period range, Utilised........:, Pending.........:,
Leave Balance...: (red, with "As at" year-month), Bal Alw To Apply: (red).

---

### US-005 | View the Application Detail Before Adding

**As a** school administrator,
**I want** to open the application's detail view from this screen,
**so that** I can see which classes are already in the batch before I add one
more.

**Priority:** P1 -- Should Have | **Confidence:** Medium (popup not staged)

#### Acceptance Criteria

- Given I press Cmd03, the application detail viewer opens (STC742) for the
  current application; when it closes, this screen is re-displayed.
- The detail viewer's own screens are not staged; its behaviour is Unable to
  determine from source code. (The program comment calls it "View Teacher
  Medical Batch Detail"; the call passes the user number and application
  number.)

**Business Rules Covered:** BR-011 (hand-off context), BR-014 (key handling)

#### User Interface

Cmd 03 = View Detail (row 22, column 60, pink, highlighted).

---

## Epic 3: Adding the Class

---

### US-004 | Add an Exceptional Class Taught by the Teacher on Leave

**As a** school administrator,
**I want** the system to accept only a class that genuinely belongs to the
teacher's leave -- taught by that teacher, not already in the batch, and
actually affected by the leave period,
**so that** leave records stay consistent with the teaching schedule.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a Class To Add number:
  - blank -> "Class# cannot be BLANK." (field highlighted).
  - already a detail row of this application (application# + class# found in
    the detail logical) -> "Class already in the application batch, ADD not
    allowed."
  - not taught by the teacher on leave (no schedule row with that teacher) ->
    "Class specified is not taught by the TEACHER on leave."
  - affected by zero class days of the leave (no scheduled lesson day of the
    week inside the leave period, with the schedule window overlapping the
    leave) -> "ClassToAdd is not affected by TeacherLeaveApplication."
- Given the class passes all checks, the screen stays ready for Cmd 07.
- Note: the affected-day count does not exclude holidays or days without
  students (unlike the day-leave module); this is as-written behaviour.

**Business Rules Covered:** BR-008 (no duplicates), BR-009 (teacher match),
BR-010 (affected days)

#### User Interface

Class To Add......: entry field (row 9, turquoise, zero-suppress,
highlighted on error, *IN22).

---

### US-006 | Accept and Hand the Add Over to the Next Stage

**As a** school administrator,
**I want** Cmd 07 to pass the validated add to the next stage of the chain,
**so that** the class is actually added to the leave application.

**Priority:** P0 -- Must Have | **Confidence:** Medium (add stage not staged)

#### Acceptance Criteria

- Given all validations pass and I press Cmd07, STC743 returns key 'KG' to
  the controller, which calls STC744 with the user number, class number,
  teacher number, application number, sequence number, year-month and a return
  key.
- The records STC744 writes and any screen it shows are Unable to determine
  from source code (its source is not staged).
- The controller's follow-up call to update total hours in the application
  (*TC745) and the 'KA' return from STC744 are both commented out; the 140714
  amendment note ("Add Seq#, for update only rec pending hrs") indicates
  pending-hours handling moved elsewhere. Unable to determine from source code.
- Given I press Cmd01 at the entry screen, the module ends; no working files
  are created or removed (this module uses none).

**Business Rules Covered:** BR-011 (hand-off), BR-013 (no working files)

#### User Interface

Cmd 07 = Accept (row 23, column 65, red). Cmd 01 = Return (row 22). Cmd 04 is
declared in the display file but has no handler (pressing it re-displays the
screen).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Add stage not staged | STC744 (the actual add) is not in the staged source; what it writes is Unable to determine from source code. | US-006 |
| Popups not staged | STC720 (application search) and STC742 (detail view) are not staged; only call signatures are known. | US-002, US-005 |
| Status 'C' check asymmetric | The "completed" check runs only on the first validation pass; flagged for review. | US-002 |
| Total-hours update commented out | The *TC745 call ("update total hours in STCAPL") is disabled in the controller. | US-006 |
| No holiday/enrolment exclusions | The affected-day count ignores holidays and empty classes; confirm this is intended. | US-004 |
| Message 05 unused | "Pls check who is accessing student before pressing Cmd 05." is defined but never raised (no Cmd 05 on this screen). | US-002 |
| File definitions not staged | STCAPL, STCREL/STCRELL5, STCETL definitions are absent; layouts inferred from usage only. | US-002, US-003 |

---

## Considerations for Modernisation

1. **Source the missing stages** (STC744, STC720, STC742) before any
   re-implementation.
2. **Unify the duplicated validation passes** (the application is validated
   twice per refresh, with the 'C' check in only one copy).
3. **Align the affected-day rule** with the day-leave module (holidays,
   student enrolment) or document the difference.
4. **Surface the backdate limit and entitlement period** on the screen instead
   of inside error messages.
5. **Remove dead code** (12034 detail-status scan, BLFLD/TBLF03/TBLF04
   lookups, unhandled CF04).

---

*Document standard: Business View v2 | Source session: December 2026*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC743_Adding_Exceptional_Classes\ (STC743CL.CLP, STC743.RPG, STC743FM.DSPF)*