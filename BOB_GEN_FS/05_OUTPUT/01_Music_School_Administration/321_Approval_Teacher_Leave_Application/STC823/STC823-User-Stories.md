# Approval Teacher Leave Application
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Approval Teacher Leave
Application module (STC823) from the perspective of the people who use it. Stories are
written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Approval Teacher Leave Application |
| Primary Program | STC823 |
| Controller | None -- no CLP wrapper (called directly from the menu/job) |
| Menu | Music School Administration -- Teacher Leave / Class Relief area (exact menu option Unable to determine from source code) |
| Access Level | No program-level gate; school scoping via the shared school-authority check per record |
| Source Files | STC823.RPG, STC823FM.DSPF |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Approval Teacher Leave Application module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Authorization | US-001, US-002 | Opening the module and the school scope the user can see |
| Epic 2: Finding Pending Leave Applications | US-003, US-004, US-005 | Browsing and filtering the pending list |
| Epic 3: Approving Leave Applications | US-006 | Marking and approving the selected applications |

---

## How to Access This Module

This module is accessed from the teacher leave / class relief area of the Music School
Administration menu. It has no program-level access gate (no CLP); authorisation is
enforced by the calling menu and IBM i object authority, and the visible list is
restricted to the user's authorised schools.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave / Class Relief area | (exact option Unable to determine from source code) | STC823 (directly -- no CLP) |

---

## Epic 1: Access and Authorization

This epic covers how the approver opens the module and what scope of data they can see.

---

### US-001 | Open the Approval Teacher Leave Application Screen

**As a** teacher leave approver,
**I want to** open the approval screen and immediately see the date, time, the earliest
application date that can be approved, and the list of pending leave applications,
**so that** I can start approving waiting applications without any extra setup steps.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the module from the menu: the Approve Teacher Leave Application screen
  opens directly. There is no program-level login or school-user gate inside the module.
- Given the screen opens: the header shows the current date and time, and the "Earliest
  Leave Application Date For Approval" is shown in day/month/year format.
- Given the screen opens: the pending list contains only applications applied on or after
  that earliest date, whose class relief status is still waiting, from schools I am
  authorised for.
- Given my IBM i user profile is not registered in the user preference file: the module
  still opens and continues with a zero user number (what I can then see depends on the
  school-authority check's handling of a zero user number).
- Given I press Cmd01 (Return): the module closes and I return to the menu.

**Business Rules Covered:** BR-001 (no CLP gate), BR-002 (user number resolution),
BR-004 (approval date window), BR-007 (only waiting relief records)

**Key Dependency:** Requires system option 8307 ("max # of days relief after leave applied
date") to be maintained. If the option is missing, the window is zero days and only
applications applied today are visible.

#### User Interface

**Screen:** Approve Teacher Leave Application (green-screen title: 'Approve Teacher Leave
Applicati-on', DDS record formats: SCRN1 control, SCRN2 subfile, SCRN3 footer). The
screen header shows the centred system name, the date (row 1) and the time (row 2). The
filter fields (Teacher# and From Application#) are on row 4 and the earliest approval date
on row 5. The pending list occupies rows 8-20 with column headers on rows 6-7.

---

### US-002 | See Only Applications From Schools I Am Authorised For

**As a** teacher leave approver,
**I want to** be shown only applications from schools that I am authorised for,
**so that** I never have to consider (and cannot approve) applications from schools
outside my scope.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the pending list is being built: every candidate application is checked against my
  authorised schools before it is shown.
- Given a candidate application belongs to a school I am not authorised for: it is
  silently excluded from the list. No error is shown and no count is displayed.
- Given I am authorised for multiple schools: the list mixes applications from all of my
  authorised schools. (Note: the list columns do not show the school -- the approver sees
  application number, teacher number and name, leave type, dates, start time and total
  hours only.)

**Business Rules Covered:** BR-003 (school authorisation filter)

**Key Dependency:** Depends on the shared school-authority check (SGM527) and on the
user's authorised-school setup. The per-record check means a large pending list causes one
check per candidate record.

#### User Interface

**Screen:** Approve Teacher Leave Application (green-screen title: 'Approve Teacher Leave
Applicati-on', DDS record format: SCRN1). No separate screen or prompt for this filter --
it is applied silently while the list is loaded.

---

## Epic 2: Finding Pending Leave Applications

This epic covers how the approver locates the specific applications they want to approve.

---

### US-003 | Browse the Pending Leave Applications List

**As a** teacher leave approver,
**I want to** page through the full list of waiting leave applications with the Roll
keys,
**so that** I can review every pending application, including those beyond the first
screen page.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen is open: the list shows up to 13 application rows per page, with
  columns for the selection flag, application number, teacher number, teacher name, leave
  type code, leave start date, leave end date, start time, and total hours.
- Given there are more than 13 matching applications: I can page forward and backward
  with the Roll-Up and Roll-Down keys (the footer prompts "Roll Keys to Page").
- Given the list is empty: no rows are shown; pressing Cmd07 simply re-displays the
  screen.
- Given a pending record's application no longer exists (for example voided elsewhere): it
  does not appear in the list.

**Business Rules Covered:** BR-007 (waiting records only), BR-008 (application must
exist), BR-014 (13-row pages), BR-004 (date window)

#### User Interface

**Screen:** Approve Teacher Leave Application (green-screen title: 'Approve Teacher Leave
Applicati-on', DDS record format: SCRN2 for the list rows). Column headers (rows 6-7):
"X", "App#", "Tchr#", "Name", "Type", "Leave Start", "End", "Start Time", "Total Hours".
The total hours column is shown in red; the leave type column in yellow; the application
number in pink.

---

### US-004 | Filter the Pending List by Teacher

**As a** teacher leave approver,
**I want to** enter a teacher number to restrict the list to that teacher's applications,
**so that** I can quickly approve all of one teacher's waiting applications.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a valid teacher number: the teacher's full name is shown in green next to
  the field, and the list is restricted to that teacher's waiting applications.
- Given I enter a teacher number that is not in the teacher master: the error "Teacher is
  not exist, please check !" is shown on the error line, the teacher field is highlighted,
  and the screen re-displays for correction.
- Given I enter a teacher number that exists but has no leave applications on record: the
  error "Teacher record not found, please check !" is shown, the teacher field is
  highlighted, and the screen re-displays.
- Given I clear the teacher field (0) and press Enter: the teacher filter is removed and
  the list returns to all teachers in scope.

**Business Rules Covered:** BR-005 (teacher filter with two-stage validation)

#### User Interface

**Screen:** Approve Teacher Leave Application (green-screen title: 'Approve Teacher Leave
Applicati-on', DDS record format: SCRN1). Teacher# entry at row 4 column 13; resolved
teacher name at row 4 column 19 (green); error message at row 21 (red).

---

### US-005 | Filter the Pending List From a Specific Application Number

**As a** teacher leave approver,
**I want to** enter a "From Application#" so that only applications with a number greater
than it are listed,
**so that** I can resume approval work from where I stopped on a long list, or work
through a numbered batch.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a From Application# (for example 100): only waiting applications numbered
  above 100 are listed (application 100 itself is NOT included).
- Given I enter both a Teacher# and a From Application#: the teacher filter is ignored --
  the From Application# wins (the screen labels the two fields with "Or" between them) and
  the teacher name display is suppressed.
- Given I clear the From Application# (0): this filter is removed and the list is no
  longer restricted by application number.

**Business Rules Covered:** BR-006 (from-application filter overrides teacher filter)

#### User Interface

**Screen:** Approve Teacher Leave Application (green-screen title: 'Approve Teacher Leave
Applicati-on', DDS record format: SCRN1). 'From Application#:' label at row 4 column 53
with the entry field at row 4 column 72; the literal "Or" appears between the Teacher# and
From Application# fields (row 4 column 50).

---

## Epic 3: Approving Leave Applications

This epic covers the approval action itself.

---

### US-006 | Approve the Selected Leave Applications

**As a** teacher leave approver,
**I want to** mark specific list rows with an "X" and approve them with one Cmd07 press,
**so that** I can approve exactly the applications I have reviewed, in one pass.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark one or more list rows with "X" and press Cmd07 (Accept): each marked
  application is approved by the approval program in list order, one call per marked row,
  passing my user number and the application number.
- Given I mark no rows and press Cmd07: nothing is approved and the screen simply
  re-displays.
- Given I leave some rows unmarked: those applications remain waiting and will appear in
  the list again.
- Given a Cmd07 pass has completed: the pending list is refreshed with the same filters;
  applications whose relief is no longer waiting drop off the list.
- The detailed data effects of an approval (status changes, audit, payroll or relief
  updates) happen inside the approval program (STC719) whose source was not available in
  the staged sources -- the exact side effects are Unable to determine from source code
  until STC719 is reviewed.

**Business Rules Covered:** BR-009 (explicit per-record approval via STC719), BR-010
(post-approval refresh), BR-013 (this module itself writes no data)

#### User Interface

**Screen:** Approve Teacher Leave Application (green-screen title: 'Approve Teacher Leave
Applicati-on', DDS record format: SCRN2 for the selection flag). The "X" selection flag is
the first column of each list row (row 8, column 2). The footer shows 'Cmd 01 = Return',
'Select with an "X"' and 'Cmd 07 = Accept'. There is no confirmation prompt before
approvals run, and no summary is shown of what was approved before the list refreshes.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No program-level authorisation | The module has no CLP and no school-user authentication gate. Access control depends on the calling menu and IBM i object authority; the school-authority filter only limits the visible list, not the ability to open the module. | US-001 |
| Zero user number fallback | An unregistered IBM i profile runs the module with user number 0. The visible scope in that case depends on how the school-authority check treats a zero user number -- not determinable from the staged source. | US-001 |
| Approval side effects undocumented | Everything Cmd07 does beyond invoking the approval program per application happens inside STC719, whose source was not found in the staged BIBASSRC sources. | US-006 |
| No approval confirmation or feedback | Approvals run with no "Are you sure?" prompt and no summary of approved items before the list refreshes. An accidental Cmd07 approves every marked row. | US-006 |
| Leave type shown as code only | Approvers see a 2-character code, not a description, in the list. | US-003 |
| Date window depends on a system option | If system option 8307 is not maintained, only today's applications are approvable. | US-001 |
| Unused error message | The message "Leave Application# not exist, please check !" is defined in the program but can never be displayed. | US-004 |

---

## Considerations for Modernisation

1. **Add the standard entry gate.** Bring this module in line with the rest of the system
   by adding the usual school-user authentication wrapper, and reject (or clearly flag)
   unregistered profiles instead of falling back to user number 0.

2. **Add an approval confirmation and feedback.** Show a summary of the marked
   applications and request confirmation before approvals run; afterwards, show which
   applications were approved and surface any failures from the approval program.

3. **Show the school on each row.** The list hides the school number, yet the list is
   filtered by school authority. Adding a school column would make multi-school
   approvals auditable at a glance.

4. **Show leave type descriptions.** Resolve the 2-character leave type code to its
   description from the leave type master.

5. **Recover or re-specify STC719.** The approval program's source is missing from the
   source library; migration requires a complete specification of its behaviour.

6. **Replace the chained date utilities.** The start-up date computation uses five
   shared utility programs in sequence; modern RPG date built-ins would simplify this.

---

*Document standard: Business View v2 | Source session: December 2026*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC823_Approval_Teacher_Leave_Application\*
