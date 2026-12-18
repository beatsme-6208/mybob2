# Teacher No Pay Leave Application
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher No
Pay Leave Application module (STC746CL / STC746) from the perspective of the
people who use it. Stories are written in plain business language, grouped by
theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

Scope note: the no-pay leave flow is a five-stage chain (STC746 -> STC747 ->
STC748 -> STC749 -> STC750) driven by the controller STC746CL. Only the entry
stage (STC746) and the controller are available in the staged source, so the
stories below cover the entry stage in full and the downstream stages only as
far as the controller proves their existence and parameter shape. Anything
beyond that is stated as "Unable to determine from source code."

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher No Pay Leave Application |
| Primary Program | STC746 (entry stage of a five-program chain) |
| Controller | STC746CL |
| Menu | Music School Administration -- Teacher Leave |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='STC746') |
| Source Files | STC746CL.CLP (105 lines), STC746.RPG (169 lines), STC746FM.DSPF (77 lines) |
| Business Area | Music School Administration |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Entry and Validation | US-002, US-003 | Selecting the teacher and understanding the payment rule |
| Epic 3: Workflow Navigation | US-004, US-005, US-006 | Moving through, back, and out of the chain |

---

## How to Access This Module

This module is accessed from the Teacher Leave area of the Music School
Administration menu. The screen title is "Teacher No Pay Leave Entry".

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave | Teacher No Pay Leave Application | STC746CL |

---

## Epic 1: Access and Security

---

### US-001 | Access the Module as an Authorised School User

**As a** school administrator,
**I want to** be sure that only authorised school staff can open the Teacher
No Pay Leave Application module,
**so that** unpaid-leave records (which drive teacher pay deductions) are
protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's
  identity against the registered School Users, then only users with a School
  User account and the required access level (minimum 1) for program 'STC746'
  are allowed in.
- Given an authorised user passes the check, the entry screen opens.
- Given an unauthorised user attempts to open the module, the screen never
  appears and the user is returned to the previous menu without an error
  message.

**Business Rules Covered:** BR-001 (access check required)

#### User Interface

No screen is presented during the access check. The entry screen title is
'Teacher No Pay Leave Entry' (DDS record format: SCRN1).

---

## Epic 2: Entry and Validation

---

### US-002 | Select the Teacher on the No-Pay Leave Entry Screen

**As a** school administrator,
**I want to** enter or search the teacher for whom no-pay leave is requested,
with the teacher's name confirmed on screen,
**so that** the deduction is applied to the right person.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd02, the common teacher search opens; selecting a teacher
  fills the Teacher# field and the system fetches the teacher's name from the
  teacher master.
- Given I type a teacher number directly, on each refresh the system checks
  that the number is not blank and that the teacher exists in the teacher
  master, showing the first failing message in red.
- Given the teacher exists, the system checks that the teacher has a leave
  entitlement record; if not, the entry is rejected with "Teacher Leave
  Entitlement Record not SETUP, please check!" and both the teacher and
  leave-type fields are highlighted.
- The Leave Type field always shows 'LV' and cannot be edited; the leave
  description beside it is read from the leave type master.
- Given no entitlement record blocks me and I press Cmd07, the entry is
  released to the next stage of the workflow.

**Business Rules Covered:** BR-002 (leave type fixed to 'LV'), BR-003
(teacher must exist), BR-004 (name from teacher master), BR-006 (entitlement
record required), BR-007 (description from leave type master)

#### User Interface

**Screen:** Teacher No Pay Leave Entry (SCRN1). Teacher# entry field (yellow,
zero-suppress edit, highlighted on error); teacher name output; Leave Type
'LV' output-only (pink); leave description output (blue); Note block rows 4-6
(green); error line row 20 (red). Footer: Cmd 01=Return, Cmd 02=SrchTeacher,
Cmd 07=Accept.

---

### US-003 | See the Payment Rule for No-Pay Leave Before Entering

**As a** school administrator,
**I want** the screen to state how no-pay leave affects pay,
**so that** I apply the leave with the correct financial expectation.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the entry screen is displayed, a standing green note is visible:
  "This program Deduct Payment from Form Teacher and Payment will be made to
  Relief Teacher whereby the deduction/payment rate is computed based on the
  respective teacher commission rate."
- Given I read the note, I understand that accepting a no-pay leave causes a
  deduction from the absent (form) teacher's pay and a payment to the relief
  teacher, both derived from the two teachers' commission rates.
- Given the September 2018 amendment note in the program header, business
  should be aware that fixed-pay teachers are not supposed to apply for no-pay
  leave; this restriction is not enforced on the staged entry screen (its
  enforcement point is Unable to determine from source code).

**Business Rules Covered:** BR-009 (payment model note), BR-008 (fixed-pay
rule, enforced elsewhere)

#### User Interface

Note block on screen rows 4-6, columns 16-77, green with reverse image and
highlight.

---

## Epic 3: Workflow Navigation

---

### US-004 | Move Through the No-Pay Leave Workflow Step by Step

**As a** school administrator,
**I want** the no-pay leave application to advance through a sequence of
steps after I accept the teacher entry,
**so that** the remaining details (period, unit, review) are completed in a
guided order.

**Priority:** P0 -- Must Have | **Confidence:** Medium (downstream stages not
staged)

#### Acceptance Criteria

- Given the teacher entry passes all checks and I press Cmd07, the controller
  creates the per-session working files and calls the second stage (STC747)
  with my user number, the teacher number, the leave type 'LV', and buffers
  for leave unit, start/end dates, time and remark.
- Given the second stage completes without a return key, the controller calls
  the third stage (STC748), then the fourth (STC749), and finally the fifth
  and last stage (STC750), passing the same buffer set forward at each step.
- Given the final stage returns, the controller removes the working-file
  members and ends the module.
- The screens, validation, and records produced by stages 2-5 are Unable to
  determine from source code (their sources are not staged); only their
  existence, order, and parameter shape are proven by the controller.

**Business Rules Covered:** BR-010 (hand-off to the chain), BR-012 (session
working files)

#### User Interface

Entry-stage screen only; later stages' screens are not staged.

---

### US-005 | Go Back to a Previous Step to Correct an Entry

**As a** school administrator,
**I want** to return from a later step to the previous one,
**so that** I can correct a mistake without restarting the whole application.

**Priority:** P1 -- Should Have | **Confidence:** Medium (controller-proven)

#### Acceptance Criteria

- Given I press Cmd01 (Return) at the second stage (STC747), the controller
  removes the working-file members and starts the chain again at member
  creation (i.e. the session restarts from the entry stage).
- Given I press Cmd01 at the third stage (STC748), the controller returns to
  the second stage without removing the working-file members.
- Given I press Cmd01 at the fourth stage (STC749), the controller returns to
  the third stage without cleanup.
- Given I press Cmd01 at the entry stage (STC746), the module ends.
- Note: the difference in cleanup behaviour between the second-stage return
  and the later returns is as written in the controller source (BR-011); it
  is flagged as an observation, not a recommendation.

**Business Rules Covered:** BR-011 ('KA' semantics per stage)

#### User Interface

Cmd 01=Return is available on every staged screen; the downstream screens'
key layouts are not staged.

---

### US-006 | Exit the Module Cleanly After Accepting or Cancelling

**As a** school administrator,
**I want** the module to clean up after itself when I finish,
**so that** no session data is left behind.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the chain reaches its final stage, the controller removes all five
  working-file members (WRKREGL1, WRKREGL5, WRKREG, WRKTMLL1, WRKTML) and
  releases the file overrides before ending.
- Given I cancel at the entry stage (Cmd01), the module ends without having
  created any working files.
- Given an unauthorised user is rejected at the access check, no screen and no
  working files are involved.

**Business Rules Covered:** BR-012 (session working files), BR-001 (access)

#### User Interface

No user action beyond Cmd01 / chain completion; cleanup is automatic.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Downstream chain not staged | STC747, STC748, STC749 and STC750 are not in the staged source. All behaviour after teacher selection is Unable to determine from source code. | US-004, US-005 |
| Fixed-pay rule not visible | The program header (amendment 110918) says fixed-pay teachers may not apply for no-pay leave, but the staged entry program contains no such check. | US-002, US-003 |
| Quit-date check moved | The "Teacher is no longer ACTIVE." check was removed from this stage in July 2016 ("move to next prog"); whether it is re-applied downstream is unknown. | US-002 |
| Unused error messages | "Teacher is no longer ACTIVE." and "Invalid Entitlement Type entered!" are defined but never raised by the staged code. | US-002 |
| Cmd 09 unhandled | The display file declares a Cmd 09 key with no program handler; pressing it silently re-displays the screen. | US-002 |
| Controller quirks | The WRKREG override is issued twice; 'KA' returns from stages 3/4 skip the cleanup that stage 2's return performs. Flagged for review. | US-005, US-006 |

---

## Considerations for Modernisation

1. **Source the missing chain stages** (STC747-STC750) before any
   re-implementation -- the entry stage alone is a small fraction of the
   module.
2. **Make the leave type data-driven** instead of hard-coding 'LV'.
3. **Reinstate the quit-date check** and locate the fixed-pay restriction
   referenced by the 2018 header amendment.
4. **Replace member-based working files** with temporary tables.
5. **Model the chain as a single workflow** with explicit back/forward
   navigation instead of per-stage 'KA' GOTO semantics.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source confirmed from local staged source: 01_SOURCE_FILE\STC746_Teacher_No_Pay_Leave_Application\ (STC746CL.CLP, STC746.RPG, STC746FM.DSPF)*
