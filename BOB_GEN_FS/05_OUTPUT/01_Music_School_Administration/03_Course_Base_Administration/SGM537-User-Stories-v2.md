# Course Base Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Course Base Administration
module (SGM537) from the perspective of the people who use it. Stories are written in plain
business language and grouped by theme so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I get
a business outcome]. Acceptance criteria describe what must be true for the story to be
considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Course Base Administration |
| Primary Program | SGM537 |
| Controller | SGM537CL |
| Menu | YMACA1 -- Course Administration |
| Business Area | Music School Administration |
| Primary Users | School Administrators, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the Course Base Administration module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding and Browsing Records | US-002 | Locating the right classification record |
| Epic 3: Maintaining Course Classification Data | US-003, US-004, US-005 | Creating, editing, and removing records |
| Epic 4: Reporting | US-006 | Producing printed listings |

---

## How to Access This Module

This module is accessed from the Course Administration menu (YMACA1). Select Option 1 --
Course Base Maintenance -- to launch the program. Access is subject to the School User
security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| YMACA1 -- Course Administration | 1 | SGM537CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Course Base Administration module and what happens
when access is verified before the screen appears.

---

### US-001 | Secure Access to Course Base Administration

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open the Course Base maintenance screen,
**so that** sensitive course classification data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the Course Base Administration module, when the system checks the
  user's identity against the list of registered School Users, then only users with a School
  User account and the required access level for this module are allowed in. Everyone else is
  turned away before the screen is shown.
- Given an authorised user passes the access check, then the Course Base maintenance screen
  opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and
  the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date user
accounts and access levels. If the user register is unavailable, no one can open this module.

#### User Interface

No screen is presented to the user during the access check. The check runs silently in the
background before any screen is displayed. If the user passes, the Course Base Maintenance
screen opens immediately (green-screen title: 'Course Base File Maintenance', DDS record
format: SCRN1). If the user does not pass, the system returns quietly to the calling menu
without any error message or login prompt.

---

## Epic 2: Finding and Browsing Records

This epic covers how a School Administrator locates the course classification record they want
to work with -- whether they know the code, want to search by name, or just want to browse
through records.

---

### US-002 | Find the Right Course Base Record

**As a** School Administrator,
**I want to** quickly find a specific course base classification -- either by typing in the code,
searching by name, or paging through the list,
**so that** I can get to the record I need without wasting time, regardless of whether I
remember the exact code.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the code: I can type the Base, Sub-Base, Category, and Sub-Category numbers
  directly into the entry screen and the system will load that record.
- Given I do not know the code: I can open a search popup where I browse or filter
  classifications by name, then click to select the one I want. The system fills in the
  codes for me.
- Given I want to browse: I can page forward or backward through all classification records
  one at a time using the page-up and page-down keys. The list wraps around at the beginning
  and end.
- Given I press the Exit key at any time on the entry screen: the module closes and I return
  to the menu.

**Business Rules Covered:** BR-017 (page-forward wraps at end), BR-018 (page-back wraps at start)

#### User Interface

**Screen:** Course Base Maintenance (green-screen title: 'Course Base File Maintenance',
DDS record format: SCRN1). Key Entry Mode -- A full-screen form (24 rows x 80 columns) with
the school name and current date/time in the header. The body shows four numeric entry fields
stacked vertically: Course Base Number, Sub-Base Number, Category Number, and Sub-Category
Number. Each number field is followed on the same row by its corresponding classification name
(shown in green once a valid code is entered). Available action keys shown at the bottom:
Cmd01 (Return/Exit), Cmd03 (Course Base Search -- opens a name-based search popup), Cmd05
(Print). Page-Up and Page-Down keys navigate through records when browsing.

---

## Epic 3: Maintaining Course Classification Data

This epic covers the core business activities of creating new course classification records,
editing their details, and removing records that are no longer needed. The Course Base
hierarchy has four levels: Base, Sub-Base, Category, and Sub-Category.

---

### US-003 | Set Up and Edit Course Base Classification Details

**As a** School Administrator,
**I want to** create or update the name, status, and financial account assignment for a course
base classification record,
**so that** the course catalogue is correctly organised and linked to the right General Ledger
account for financial reporting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open an existing or new classification record: the detail screen shows the full name
  (up to 40 characters), a short display name (up to 8 characters), a status code with its
  description, and the linked Finance Major Account.
- Given I leave the short name blank: the system automatically fills it with the beginning of
  the full name so I do not have to type it twice.
- Given I am not sure which status code to use: I can type a question mark in the status field
  and a lookup list appears. I select a value from the list and the description fills in
  automatically.
- Given I am working on a top-level (Base) classification: I must assign a Finance Major
  Account. If I leave it blank, the system will not let me save.
- Given I enter a Finance Major Account code: the system checks it is a real account in the
  finance system. If it does not exist, I will see an error and must correct it before saving.
- Given I save the record: the system records who made the change and when, automatically,
  without any extra steps on my part.
- Given I am creating a new record at Sub-Base, Category, or Sub-Category level: the system
  checks that all parent levels already exist before allowing me to save. I cannot create a
  child record without a parent.

**Business Rules Covered:** BR-003 to BR-015 (hierarchy integrity, mandatory fields, status
lookup, finance account validation, audit trail recording)

**Note for Business Owners:** The Finance Major Account search popup requires a connection to
the General Ledger module. If that module is not available, users must type the account code
directly and the system will still validate it against the finance account list.

#### User Interface

**Screen:** Course Base Maintenance (green-screen title: 'Course Base File Maintenance',
DDS record format: SCRN1). Detail Mode -- Once a record is loaded, the screen expands to show
the full set of fields: Description (yellow, up to 40 characters), Short Name (yellow, up to
8 characters), Base Status (1-character code with its description shown alongside), Finance
Major Account (numeric code with account name shown alongside), and a read-only audit trail
section showing who created the record and when, and who last updated it and when. Any field
containing an error is highlighted in red on screen row 20. Available action keys shown at the
bottom: Cmd01 (Return/Cancel), Cmd04 (Finance Major Account Search), Cmd07 (Accept/Save),
Cmd24 (Delete -- existing records only, shown in red).

---

### US-004 | Save Changes or Discard Without Saving

**As a** School Administrator,
**I want to** either confirm and save my changes to a classification record, or cancel out
cleanly without leaving any incomplete data behind,
**so that** I can correct mistakes and work confidently without worrying about corrupting
the data.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I have finished editing a record and press the Accept key: the system saves all
  changes immediately. The screen returns to the entry mode ready for my next action.
- Given I press the Cancel key while editing a record that already existed: no changes are
  saved. The screen returns to the entry mode and the original record is unchanged.
- Given I entered a new record code and then press Cancel before saving: the system
  automatically cleans up the incomplete record so no empty placeholder is left in the system.

**Business Rules Covered:** BR-013 (audit trail on save), BR-015 (auto-cleanup of new record
on cancel)

#### User Interface

**Screen:** Course Base Maintenance (green-screen title: 'Course Base File Maintenance',
DDS record format: SCRN1). Detail Mode -- The Save action is triggered by pressing Cmd07
(Accept), shown in red at the bottom of the screen as 'Cmd 07 = Accept'. The Cancel action
is Cmd01 (Return), shown at the bottom left as 'Cmd 01 = Return'. After either action, the
screen transitions back to key-entry mode where the four hierarchy code fields are blank and
ready for the next record.

---

### US-005 | Remove a Course Base Classification

**As a** School Administrator,
**I want to** permanently remove a course base classification record that is no longer needed,
**so that** the course catalogue stays clean and only contains active, relevant classifications.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I am viewing an existing record on the detail screen: the Delete option is available.
- Given I choose to delete: the record is permanently removed and I am returned to the entry
  screen.
- Given a new record has not been saved yet: the Delete option is not available until the
  record is first saved.

**Business Rules Covered:** BR-016 (delete is immediate)

**Important note for modernisation:** The current system does not ask for confirmation before
deleting. It also does not check whether child records (sub-base, category, sub-category levels
below this record) still exist. These are known risks that should be addressed in any future
redesign.

#### User Interface

**Screen:** Course Base Maintenance (green-screen title: 'Course Base File Maintenance',
DDS record format: SCRN1). Detail Mode -- This is the same screen used to view and edit
records (see US-003), but with the Delete action key now visible. When an existing record is
displayed, a red 'Cmd 24 = Delete' label appears at the bottom of the screen. This action key
is hidden when creating a new record that has not yet been saved. Pressing Cmd24 immediately
removes the record -- no confirmation prompt is shown.

---

## Epic 4: Reporting

This epic covers how staff produce printed listings of Course Base master data, either as a
full listing for management review or as a targeted selection of specific entries.

---

### US-006 | Print a Course Base Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of course base classification records -- either the
full catalogue or a hand-picked selection,
**so that** management can review the course classification structure on paper and verify it
is correct and up to date.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press the Print key: a print prompt screen appears asking whether I want to print
  everything or select specific entries.
- Given I choose to print the full listing: the report is submitted to run in the background
  (batch). I receive a notification confirming the job has been queued. I do not have to wait
  for it to finish before continuing my work.
- Given I choose to select specific entries: a selection screen opens where I can tick the
  records I want to include. The report prints only those selected entries.
- Given either print option completes: I am returned to the main entry screen ready to
  continue.

**Business Rules Covered:** BR-019 (full listing submits to batch with notification), BR-020
(selective print uses multi-select subfile)

**Note for Business Owners:** The full listing report depends on two shared batch utilities.
If these utilities are not available in the target environment, the full listing option will
not work. The selective print option does not depend on them and will still function.

#### User Interface

**Screen:** Course Base Maintenance -- Print Prompt (green-screen title: 'Course Base File
Maintenance', DDS record format: SCRN2). A simple full-screen prompt (24 rows x 80 columns)
showing the school name and current date/time in the header. The body displays one instruction:
'Enter To Print entire file or Cmd05 to select Course Base', with a note that the job will be
submitted to batch. The user has two choices: press Enter to queue the full listing, or press
Cmd05 to open the selection screen. Cmd01 returns to the main screen without printing.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these when
planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No delete confirmation | Records are permanently deleted with a single key press and no warning. There is no undo. | US-005 |
| No child-record protection on delete | Deleting a parent classification does not check for or remove child records below it. This can leave orphaned sub-base, category, or sub-category records with no parent. | US-005 |
| Minimum access level is hardcoded | The required access level to use this module is set in the program source code. Changing it requires a code change and recompile, not a configuration setting. | US-001 |
| Date utilities are external dependencies | Date formatting and conversion depend on two shared utility programs (DATE10, DAT507) that are not part of this module. If they are unavailable in the target environment, date display will not work. | US-003, US-004 |
| Finance Major Account search is an external dependency | The GL Major Account search popup (GL0083) is not in the Music School source library. If it is unavailable, users must type account codes manually with no search assistance. | US-003 |

---

## Considerations for Modernisation

1. Add a delete confirmation dialog. The current behaviour is an immediate, permanent delete
   with no warning. Modern systems universally include an 'Are you sure?' step.
2. Protect against orphan records on delete. When a parent classification is deleted, the
   system should either prevent the delete if child records exist, or offer to cascade-delete
   the entire subtree.
3. Make access level configurable. The minimum access level required to use this module is
   currently a fixed setting in the program code. In a modern system, this should be
   configurable through the security management screen without requiring a code change.
4. Replace date utilities with built-in functions. Date formatting and conversion currently
   depend on two external utility programs. Modern platforms handle dates natively and do not
   require these.
5. Clarify Finance Major Account requirement across hierarchy levels. Currently, only the
   top-level (Base) classification requires a Finance Major Account. It is optional for all
   lower levels. Business owners should confirm whether this is intentional or whether lower
   levels should also be required to have an account assigned.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from live BIBASSRC/SCSRC/SGM537FM source.*
