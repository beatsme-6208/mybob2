# Opening Hours Header Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Opening Hours Header
Maintenance module (SGM534CL/SGM534) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Opening Hours Header Maintenance |
| Primary Program | SGM534 |
| Controller | SGM534CL |
| Menu | Music School Administration -- Opening Hours Administration |
| Business Area | Music School Administration |
| Primary Users | School Administrators, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the Opening Hours Header Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding and Browsing Records | US-002 | Locating the right opening hour schedule |
| Epic 3: Maintaining Opening Hour Schedule Data | US-003, US-004, US-005, US-006 | Creating, editing, removing schedules and accessing detail |
| Epic 4: Reporting | US-007 | Producing printed listings |

---

## How to Access This Module

This module is accessed from the Opening Hours Administration area of the Music School
Administration menu. Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Opening Hours Administration | (option confirmed from menu system) | SGM534CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Opening Hours Header Maintenance module and what
happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Opening Hours Header Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open the Opening Hours Header
Maintenance module,
**so that** opening hour schedule data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the Opening Hours Header Maintenance module, when the system
  checks the user's identity against the list of registered School Users, then only users
  with a School User account and the required access level for this module are allowed in.
  Everyone else is turned away before the screen is shown.
- Given an authorised user passes the access check, then the Opening Hours Header
  Maintenance screen opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and
  the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date user
accounts and access levels. If the user register is unavailable, no one can open this module.

#### User Interface

No screen is presented to the user during the access check. The check runs silently in the
background before any screen is displayed. If the user passes, the Opening Hours Header
Maintenance screen opens immediately. If the user does not pass, the system returns quietly
to the calling menu. (green-screen title: 'Opening Hours Header Maintenance',
DDS record format: SCRN1)

---

## Epic 2: Finding and Browsing Records

This epic covers how a School Administrator locates the opening hour schedule they want to
work with -- whether they know the code, want to search by name, or just want to browse.

---

### US-002 | Find the Right Opening Hour Schedule

**As a** School Administrator,
**I want to** quickly find a specific opening hour schedule -- either by typing in the code,
searching by name, or paging through the list,
**so that** I can get to the schedule I need without wasting time, regardless of whether I
remember the exact code.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the code: I can type the 3-character Opening Hour Code directly into the
  entry screen and the system will load that schedule.
- Given I do not know the code: I can open a search popup where I browse schedules by
  name, then select the one I want. The system fills in the code for me.
- Given I want to browse: I can page forward or backward through all opening hour schedules
  one at a time using the Roll-Up and Roll-Down keys. The list wraps around at the beginning
  and end.
- Given I press the Exit key at any time on the entry screen: the module closes and I return
  to the menu.

**Business Rules Covered:** BR-003 (code must not be blank), BR-012 (roll-up wraps at end),
BR-013 (roll-down wraps at start)

#### User Interface

**Screen:** Opening Hours Header Maintenance (green-screen title: 'Opening Hours Header
Maintenance', DDS record format: SCRN1). Code Entry Mode -- A full-screen form (24 rows x
80 columns) with the school name and current date/time in the header. The body shows one
entry field: Opening Hour Code (3 characters) on row 10. Available action keys shown at the
bottom: Cmd01 (Return/Exit), Cmd03 (Search Opening Hr Code -- opens a name-based search
popup), Cmd04 (Mtd Details), Cmd05 (Print File). Roll-Up and Roll-Down keys navigate through
records when browsing.

---

## Epic 3: Maintaining Opening Hour Schedule Data

This epic covers the core business activities of creating new opening hour schedules, editing
their descriptions, removing schedules no longer needed, and accessing the detail time-slot
maintenance for a schedule.

---

### US-003 | Create a New Opening Hour Schedule

**As a** School Administrator,
**I want to** create a new named opening hour schedule with a code and description,
**so that** it can be assigned to schools for their operational periods to define when the
school is open.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a code that does not yet exist and press Enter: the detail screen opens with
  a blank description field. No audit trail is shown because this is a new record.
- Given I enter a description and press the Accept key: the system creates the schedule and
  automatically records who created it and when.
- Given I press the Cancel key instead of saving: nothing is created and I return to the
  entry screen. No incomplete records are left behind.
- Given I try to save with a blank description: the system shows an error and waits for me
  to fill in the description before saving.

**Business Rules Covered:** BR-003 (code not blank), BR-007 (description mandatory), BR-008
(no skeleton record written before save), BR-009 (update audit recorded), BR-010 (creation
audit set once only)

#### User Interface

**Screen:** Opening Hours Header Maintenance -- Detail (green-screen title: 'Opening Hour
Header Maintenance', DDS record format: SCRN2). A full-screen form showing the Opening Hour
Code (display only on row 7) and the Description entry field on row 9 (up to 40 characters).
For new records the audit trail section (last updated by, date, time) is hidden. Cmd07
(Accept) saves; Cmd01 (Return) cancels without saving.

---

### US-004 | Edit an Existing Opening Hour Schedule

**As a** School Administrator,
**I want to** update the description of an existing opening hour schedule,
**so that** the name accurately reflects the schedule's purpose and is easy for staff to
identify.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter an existing code and press Enter: the detail screen shows the current
  description and the audit trail -- who last updated it, the date, and the time.
- Given I edit the description and press the Accept key: the system saves the change and
  records who made this update and when.
- Given I press the Cancel key: my changes are discarded and the original description is
  unchanged. The system releases the record so other users can access it.

**Business Rules Covered:** BR-007 (description mandatory), BR-009 (update audit recorded),
BR-011 (last updated user name resolved from register), BR-016 (dates stored internally;
display requires conversion), BR-017 (record locked during edit)

#### User Interface

**Screen:** Opening Hours Header Maintenance -- Detail (green-screen title: 'Opening Hour
Header Maintenance', DDS record format: SCRN2). The description field is editable on row 9.
The audit trail section shows Last Updated By (user name and number), Last Updated Date, and
Last Updated Time on rows 12-13. These fields are shown for existing records only. Cmd07
(Accept) saves; Cmd01 (Return) cancels and releases the record lock.

---

### US-005 | Delete an Opening Hour Schedule

**As a** School Administrator,
**I want to** permanently remove an opening hour schedule that is no longer needed,
**so that** the schedule library stays clean and only contains relevant, active codes that
can be assigned to schools.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I open an existing schedule: the Delete option is available on the detail screen.
- Given I choose to delete and the schedule is currently assigned to a School Operation
  Hour record: the system refuses the delete and shows an error message. I must remove the
  assignment first.
- Given I choose to delete and the schedule is not assigned to any School Operation Hour
  record: the system permanently removes the schedule header AND all of its time-slot
  detail entries in one operation.
- There is no confirmation prompt. The delete is immediate once the system confirms the
  schedule is not in use.

**Business Rules Covered:** BR-005 (delete blocked if code in use), BR-006 (cascade delete
of all time-slot details), BR-018 (no confirmation prompt)

**Important Note for Business Owners:** The system only checks whether the schedule code is
used in School Operation Hour records. If the code is referenced in any other part of the
system, those references are not checked and would not prevent the deletion.

#### User Interface

**Screen:** Opening Hours Header Maintenance -- Detail (green-screen title: 'Opening Hour
Header Maintenance', DDS record format: SCRN2). The 'Cmd 24 = Delete' action key is shown
in red at the bottom right of the screen. If the schedule is currently assigned (in use),
an error message appears on the screen. Pressing Cmd24 when the schedule is not in use
immediately removes the schedule and all its time-slot details -- no warning is shown.

---

### US-006 | Access Time-Slot Details for a Schedule

**As a** School Administrator,
**I want to** open the time-slot detail maintenance screen for an opening hour schedule
directly from this module,
**so that** I can manage the individual day-by-day hours without navigating to a separate
menu option.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I have entered or selected a valid opening hour code on the entry screen: I can
  press Cmd04 to launch the detail time-slot maintenance.
- Given the code I entered does not exist: the system shows an error and I cannot launch
  the detail screen.
- Given I finish working in the detail screen and press Exit there: I am returned to the
  entry screen of this module.

**Business Rules Covered:** BR-003 (code must be valid and not blank before CF04), BR-015
(Cmd04 launches detail maintenance)

#### User Interface

**Screen:** Opening Hours Header Maintenance (green-screen title: 'Opening Hours Header
Maintenance', DDS record format: SCRN1). The 'Cmd 04 = Mtd Details' action key is shown in
yellow at row 22. If the code is blank or not found in the system, an error appears on the
screen before the detail module opens.

---

## Epic 4: Reporting

This epic covers how staff produce printed listings of Opening Hour schedules.

---

### US-007 | Print the Opening Hour Schedule Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of all opening hour schedules,
**so that** management can review the full schedule library on paper and verify it is
correct and up to date.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press the Print key on the entry screen: the system submits a batch job to print
  the full listing of all opening hour schedules.
- Given the job is submitted: I do not have to wait for it to finish. I can continue working
  immediately.
- Given the report runs: it shows all opening hour schedule codes and their descriptions.

**Business Rules Covered:** BR-014 (batch print submits job to background queue)

**Note for Business Owners:** The print function depends on a shared batch job submission
utility. If this utility is not available in the target environment, the print function will
not work.

#### User Interface

**Screen:** Opening Hours Header Maintenance (green-screen title: 'Opening Hours Header
Maintenance', DDS record format: SCRN1). The 'Cmd 05 = Print File' action key is shown at
row 22, column 62.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No delete confirmation | The schedule and all its time-slot detail entries are permanently deleted with a single key press and no warning. There is no undo. | US-005 |
| Delete guard checks only School Operation Hours | The system only checks whether the schedule code is assigned to a School Operation Hour record. If the code is referenced elsewhere in the system, those references are not protected and could become invalid after deletion. | US-005 |
| No warning that detail records will be removed | When a schedule is deleted, all associated time-slot entries are silently removed at the same time. The user is not warned that these detail records exist or will be removed. | US-005 |
| Minimum access level is hardcoded | The required access level to use this module is set in the program source code. Changing it requires a code change and recompile, not a configuration setting. | US-001 |
| Date utilities are shared dependencies | Date formatting and display depend on two shared utility programs that are not part of this module. If they are unavailable in the target environment, date display will not work correctly. | US-004 |
| Record locking risk | When a user opens a schedule for editing, the schedule record is locked. If the user's session terminates unexpectedly before saving or cancelling, the lock may not be released and other users cannot edit that schedule until the lock clears. | US-004 |
| Plain-text passwords in the user register | User passwords are stored as plain text in the School User register. This is a system-wide security risk, not specific to this module, but any modernisation effort must address it. | US-001 |
| Grammar error in error message | The error message shown when attempting to delete a schedule that is in use contains a grammatical error (the word "exist" instead of "exists"). This is a cosmetic defect in the user interface. | US-005 |

---

## Considerations for Modernisation

1. **Add a delete confirmation dialog.** The current behaviour deletes immediately with
   no warning. Modern systems universally include an 'Are you sure?' step, especially
   when the deletion cascades to remove all associated time-slot detail records.

2. **Show a count of detail records before cascade delete.** Before completing a delete,
   inform the user how many time-slot detail entries will also be removed so they can
   make an informed decision.

3. **Expand the delete safety check.** The current check only protects against deletion
   of a code that is used in School Operation Hour records. The check should cover all
   files and tables in the system that may reference an Opening Hour Code.

4. **Make the access level configurable.** The minimum access level is currently a fixed
   setting in the program source code. In a modern system, this should be configurable
   through the security management screen without requiring a code change.

5. **Replace shared date utilities with built-in functions.** Date formatting currently
   depends on two external shared utility programs. Modern IBM i RPG IV handles dates
   natively using built-in functions, eliminating these external dependencies.

6. **Address plain-text password storage.** This is a system-wide risk. Any modernisation
   effort must replace plain-text passwords in the user register with securely hashed
   credentials.

7. **Fix the grammatical error in the in-use error message.** Change "Opening hour code
   exist in sch operation hour table." to "Opening hour code exists in school operation
   hour table." for professional presentation.

8. **Replace record locking with optimistic concurrency.** The current approach locks
   the record for the entire duration of the SCRN2 display, which can cause contention
   when multiple users work with the same module. Modern systems use optimistic concurrency
   (check-and-compare on save) instead of holding physical locks.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGM534FM.dspf*
