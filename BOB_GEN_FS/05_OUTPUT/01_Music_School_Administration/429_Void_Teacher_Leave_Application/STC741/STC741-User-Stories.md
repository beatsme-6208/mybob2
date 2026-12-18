# Void Teacher Leave Application
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Void
Teacher Leave Application module (STC741CL / STC741) from the perspective of
the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

Scope note: the module is a single program -- STC741 performs the load, the
checks and all void writes itself; the controller STC741CL only authenticates
the user. The Cmd 02 search (STC720) and Cmd 03 detail viewer (STC742) are
external popups whose sources are not staged.

---

## Metadata

| Field | Value |
|---|---|
| Module | Void Teacher Leave Application |
| Primary Program | STC741 (single-program module) |
| Controller | STC741CL |
| Menu | Music School Administration -- Teacher Leave |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='STC741') |
| Source Files | STC741CL.CLP (31 lines), STC741.RPG (345 lines), STC741FM.DSPF (87 lines) |
| Business Area | Music School Administration |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Application Review | US-002, US-003, US-005 | Identifying the application and checking void preconditions |
| Epic 3: Voiding | US-004, US-006 | Voiding the application and releasing pending hours |

---

## How to Access This Module

This module is accessed from the Teacher Leave area of the Music School
Administration menu. The screen title is "Void Teacher Leave Applicatio-n"
(the title wraps across screen rows 2-3).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave | Void Teacher Leave Application | STC741CL |

---

## Epic 1: Access and Security

---

### US-001 | Access the Module as an Authorised School User

**As a** school administrator,
**I want to** be sure that only authorised school staff can open the Void
Teacher Leave Application module,
**so that** existing leave applications cannot be cancelled by unauthorised
users.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's
  identity against the registered School Users, then only users with a School
  User account and the required access level (minimum 1) for program 'STC741'
  are allowed in.
- Given an authorised user passes the check, the entry screen opens.
- Given an unauthorised user attempts to open the module, the screen never
  appears and the user is returned to the previous menu without an error
  message.

**Business Rules Covered:** BR-001 (access check required)

#### User Interface

No screen is presented during the access check.

---

## Epic 2: Application Review

---

### US-002 | Identify the Leave Application to Void

**As a** school administrator,
**I want to** enter or search the leave application number I want to void and
see the application's key facts on screen,
**so that** I am sure I am cancelling the right application.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02, the leave application search opens (STC720); selecting
  an application fills the Leave Application# field and the screen loads its
  facts.
- Given the application number exists, the screen shows: the teacher on leave
  (name assembled from the teacher master), the leave type and its description
  (from the leave type master), the leave period (Taken From / To), the
  application remarks, and the creation stamp (creator number, name resolved
  from the school user master, date, time).
- Given the number is blank, the screen shows "Leave Application# must not be
  BLANK !" with the field highlighted.
- Given the number does not exist, the screen shows "Leave Application# is not
  exist, please check !".
- Given the application is already voided (status 'V'), the screen shows
  "Leave Application is Voided, please check !".

**Business Rules Covered:** BR-002 (application must exist), BR-003 (not
already voided), BR-009 (description from leave type master)

#### User Interface

**Screen:** Void Teacher Leave Applicatio-n (SCRN1). Leave Application# entry
field (turquoise, zero-suppress, highlighted on error, row 6); Teacher# and
name output (row 8); Leave Type and description output (row 10); Leave Taken
From / To output (row 11); Leave Remarks output (row 14); Record Created By
and Created Date/Time output (rows 17-18); error line row 20 (red).

---

### US-003 | See Why an Application Cannot Be Voided

**As a** school administrator,
**I want** the system to refuse the void with a clear reason when the
application is no longer cancellable,
**so that** I do not accidentally destroy records that have already been
processed.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any detail record of the application is not in 'Waiting' status, the
  screen shows "DetailRecs are not all in 'Waiting' status,Void Not
  allowed!" and the void cannot proceed.
- Given the teacher has no leave entitlement record covering the leave
  period (the year-month of the leave taken-from date), the screen shows
  "Leave entitlement for the period not found." and the void cannot proceed.
- Given the application is already voided, the void cannot proceed
  ("Leave Application is Voided, please check !").
- All checks re-run on every refresh, so the screen cannot be used to accept
  a void that was valid only at an earlier moment.

**Business Rules Covered:** BR-003 (status gate), BR-004 (all-Waiting gate),
BR-005 (entitlement period gate)

#### User Interface

Error messages display on screen row 20 in red; the Leave Application# field
is highlighted (*IN21).

---

### US-005 | View the Application Detail Before Voiding

**As a** school administrator,
**I want** to open the application's detail view from this screen,
**so that** I can see which classes are in the batch -- and whether they have
been processed -- before voiding.

**Priority:** P1 -- Should Have | **Confidence:** Medium (popup not staged)

#### Acceptance Criteria

- Given I press Cmd03, the application detail viewer opens (STC742) for the
  current application; when it closes, this screen is re-displayed.
- The detail viewer's own screens are not staged; its behaviour is Unable to
  determine from source code. (The program comment calls it "View Teacher
  Medical Batch Detail"; the call passes the user number and application
  number.)

**Business Rules Covered:** BR-004 (context), BR-012 (key handling)

#### User Interface

Cmd 03 = View Detail (row 23, column 21).

---

## Epic 3: Voiding

---

### US-004 | Void the Application and Release the Pending Hours

**As a** school administrator,
**I want** Cmd 07 to void the application completely -- header, every detail
record, and the teacher's pending hours -- in one action,
**so that** the leave is cancelled cleanly and the teacher's entitlement is
returned.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all validations pass and I press Cmd07, the system:
  - updates the application header: status 'V', with cancel user (the acting
    user), cancel date (today) and cancel time (now) stamped on it;
  - updates every detail record: status 'V', pay-relief status 'V' (270121
    amendment), update user/date/time stamps and void user/date/time stamps
    (040914 amendment: "Add fields in STCREL, update voided date");
  - reduces the teacher's pending leave hours on the covering entitlement
    record by the application's hours; if Pending is less than the
    application hours it is set to zero (never negative), and the reduction
    is stamped with the update date/time and the acting user.
- Given the void completes, the module ends and the application can no longer
  be used (subsequent void attempts are refused by the already-voided check).
- Note: there is no on-screen confirmation prompt; Cmd 07 voids immediately
  once the checks pass.

**Business Rules Covered:** BR-006 (header stamp), BR-007 (detail stamps),
BR-008 (pending-hours release)

#### User Interface

Cmd 07 = Accept (row 22, column 60). On success the module ends; no success
message is shown by the staged code.

---

### US-006 | Exit the Module Cleanly

**As a** school administrator,
**I want** Cmd 01 to leave the module without changing anything,
**so that** I can back out safely.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 at any point, the module ends without any file updates
  (all writes happen only on Cmd 07).
- The module uses no session working files, so there is nothing to clean up.

**Business Rules Covered:** BR-010 (single program, no working files)

#### User Interface

Cmd 01 = Return (row 22, column 2).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Popups not staged | STC720 (application search) and STC742 (detail view) are not staged; only call signatures are known. | US-002, US-005 |
| File definitions not staged | STCAPL, STCREL and STCETL definitions are absent; stamp-field layouts inferred from usage only. | US-004 |
| Pending-hours floor | The reduction is floored at zero; if Pending was already lower than the application hours, the difference is silently lost. | US-004 |
| No confirmation prompt | Cmd 07 voids immediately; confirm this is intended. | US-004 |
| Message 05 unused | "Pls check who is accessing student before pressing Cmd 05." is defined but never raised (no Cmd 05 on this screen). | US-002 |
| 270121 stamp | The header carries a future-dated stamp ID ("270121", "Update 'Pay relief sts' ==> 'V'"); cited as-is. | US-004 |

---

## Considerations for Modernisation

1. **Source the missing popups** (STC720, STC742) before any re-implementation.
2. **Retrieve the file definitions** (STCAPL, STCREL, STCETL) to confirm the
   full stamp-field layouts.
3. **Add a confirmation step** before the void writes.
4. **Make the pending-hours release explicit** (show the before/after Pending
   figures, or refuse when Pending < application hours).
5. **Remove dead code** (BLFLD/TBLF03/TBLF04 lookups, commented DAT508 call,
   unused ERR,05).

---

*Document standard: Business View v2 | Source session: December 2026*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC741_Void_Teacher_Leave_Application\ (STC741CL.CLP, STC741.RPG, STC741FM.DSPF)*
