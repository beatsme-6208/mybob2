# Course Base Maintenance
## Business Rules Wiki (Business View)

> **Module:** Course Base Maintenance (SGM537CL / SGM537)
> **Menu:** YMACA1 -- Course Administration File Maintenance, Option 1
> **Area:** Music School Administration
> **System:** Yamaha Music (Asia) AS/400
> **Library:** BIBASSRC/SCSRC
> **Display File:** SGM537FM (record formats: SCRN1, SCRN2)
> **Version:** 2.1 -- Business View (DDS screen references added)
> **Generated:** December 2026
> **Previous Version:** SGM537-Business-Rules-Wiki-v2.md v2.0 (December 2026)

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

**Purpose:**
The Course Base Maintenance module allows school administrators to create, view, update, and
delete course classification records. These records form a four-level hierarchy -- Base,
Sub-Base, Category, and Sub-Category -- that is used to organise all courses at Yamaha school
branches. The module enforces that parent classifications must exist before child
classifications can be created, validates Finance Major Account assignments against the General
Ledger, and maintains a full audit trail of all changes.

**Screen Reference:**
The display file `SGM537FM` defines two DDS record formats:

| DDS Record Format | Business Name | Purpose |
|---|---|---|
| SCRN1 | Course Base Maintenance screen | Key entry, detail editing, delete, and search |
| SCRN2 | Print Prompt screen | Full-listing or selective print selection |

**Programs Involved:**

| Program | Type | Purpose |
|---|---|---|
| SGM537CL | CL Controller | Runs the security check and launches the main program |
| SGM537 | RPG Main Program | All screen display, validation, and database operations |
| SGM537FM | Display File | Defines the two screens: SCRN1 (maintenance) and SCRN2 (print prompt) |
| SGM538 | RPG Sub-program | Retrieves classification descriptions for all four hierarchy levels |
| SGM539 | RPG Sub-program | Classification search popup (search by name) |
| SGM540 | RPG Sub-program | Batch print program for the full Course Base listing |
| SGM542 | RPG Sub-program | Multi-selection subfile for selective printing |
| SGM580 | RPG Sub-program | School User authentication |

---

## 2. How to Access This Module

This module is accessed from the Course Administration menu (YMACA1). Select Option 1 --
Course Base Maintenance -- to launch the program. Access is subject to the School User
security check (see Section 9).

| Menu | Option | Called Program |
|---|---|---|
| YMACA1 -- Course Administration File Maintenance | 1 -- Course Base Maintenance | SGM537CL |

*Source: Menu and Programs - 14122026 SCH.xlsx*

---

## 3. User Stories

### US-001: Secure Access to Course Base Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open the Course Base Maintenance
screen,
**so that** sensitive course classification data is protected from unauthorised changes.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given a staff member opens the module, only users with a School User account and the required
  access level are allowed in. Everyone else is turned away before the screen is shown.
- Given an authorised user passes the check, the Course Base Maintenance screen opens
  immediately.
- Given an unauthorised user attempts to open the module, the screen never appears and the user
  is returned to the previous menu without an error message.

**User Interface:**
No screen is shown during the access check. The check runs silently before any screen appears.
If the user passes, SCRN1 (Course Base Maintenance screen) opens. If not, the user returns to
the calling menu without any error message or login prompt.
*(Green-screen title: 'Course Base File Maintenance', DDS record format: SCRN1)*

**Business Rules:** BR-001, BR-002

---

### US-002: Find the Right Course Base Record

**As a** School Administrator,
**I want to** quickly find a specific course base classification -- either by typing in the
code, searching by name, or paging through the list,
**so that** I can get to the record I need without wasting time.

**Priority:** P1 -- Should Have

**Acceptance Criteria:**
- Given I know the code: I can type the Base, Sub-Base, Category, and Sub-Category numbers
  directly and the system loads that record.
- Given I do not know the code: I can open a search popup, browse or filter by name, and
  select the record. The system fills in the codes for me.
- Given I want to browse: I can page forward or backward through all records. The list wraps
  at the beginning and end.
- Given I press the Exit key on the entry screen: the module closes and I return to the menu.

**User Interface:**
Screen: Course Base Maintenance -- Key Entry Mode
*(Green-screen title: 'Course Base File Maintenance', DDS record format: SCRN1)*

Four numeric entry fields stacked vertically: Course Base Number, Sub-Base Number, Category
Number, Sub-Category Number. Each field is followed by the classification name in green once
a valid code is entered. Action keys: Cmd01 (Exit), Cmd03 (Search popup), Cmd05 (Print
Prompt -- switches to SCRN2). Page-Up / Page-Down for browsing.

**Business Rules:** BR-017, BR-018

---

### US-003: Set Up and Edit Course Base Classification Details

**As a** School Administrator,
**I want to** create or update the name, status, and financial account assignment for a course
base classification record,
**so that** the course catalogue is correctly organised and linked to the right General Ledger
account.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I open a record: the screen shows the full name (up to 40 characters), a short display
  name (up to 8 characters), a status code with its description, and the linked Finance Major
  Account.
- Given I leave the short name blank: the system fills it automatically from the full name.
- Given I type a question mark in the status field: a lookup list appears. I select a value
  and the description fills in automatically.
- Given I am working on a top-level (Base) classification: a Finance Major Account is
  mandatory. If blank, the system will not save.
- Given I enter a Finance Major Account code: the system validates it exists in the finance
  system. If not, an error appears and saving is blocked.
- Given I save: the system records who made the change and when, automatically.
- Given I create a Sub-Base, Category, or Sub-Category record: all parent levels must already
  exist. I cannot create a child record without a parent.

**User Interface:**
Screen: Course Base Maintenance -- Detail Mode
*(Green-screen title: 'Course Base File Maintenance', DDS record format: SCRN1)*

Fields shown: Description (yellow), Short Name (yellow), Base Status (1-char code with
description), Finance Major Account (code with account name), read-only audit trail (created
by, created date/time, updated by, updated date/time). Errors shown in red. Action keys:
Cmd01 (Cancel), Cmd04 (Finance Major Account Search), Cmd07 (Accept/Save), Cmd24 (Delete --
existing records only, shown in red).

**Business Rules:** BR-001 to BR-016

---

### US-004: Save Changes or Discard Without Saving

**As a** School Administrator,
**I want to** confirm and save my changes, or cancel out cleanly without leaving incomplete
data behind,
**so that** I can correct mistakes without worrying about corrupting the data.

**Priority:** P0 -- Must Have

**Acceptance Criteria:**
- Given I press Accept: all changes are saved immediately. The screen returns to entry mode.
- Given I press Cancel on an existing record: no changes are saved. The original record is
  unchanged.
- Given I press Cancel on a new record I have not yet saved: the system cleans up the
  incomplete record automatically.

**User Interface:**
Screen: Course Base Maintenance -- Detail Mode
*(Green-screen title: 'Course Base File Maintenance', DDS record format: SCRN1)*

Cmd07 (Accept/Save) shown in red at the bottom. Cmd01 (Return/Cancel) shown at the bottom
left. After either action, screen returns to key-entry mode (SCRN1).

**Business Rules:** BR-013, BR-015

---

### US-005: Remove a Course Base Classification

**As a** School Administrator,
**I want to** permanently remove a course base classification record that is no longer needed,
**so that** the course catalogue stays clean and contains only active classifications.

**Priority:** P1 -- Should Have

**Acceptance Criteria:**
- Given I am viewing an existing record: the Delete option is available.
- Given I choose to delete: the record is permanently removed and I am returned to the entry
  screen.
- Given a new record has not yet been saved: the Delete option is not available.

**User Interface:**
Screen: Course Base Maintenance -- Detail Mode
*(Green-screen title: 'Course Base File Maintenance', DDS record format: SCRN1)*

'Cmd 24 = Delete' shown in red at the bottom only when viewing an existing record. This key
is hidden for new unsaved records. Deletion is immediate -- no confirmation prompt is shown.

> **Important:** The current system does not ask for confirmation before deleting. It also
> does not check whether child records exist below the record being deleted. See Section 11.

**Business Rules:** BR-016

---

### US-006: Print a Course Base Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of course base classification records -- either the
full catalogue or a hand-picked selection,
**so that** management can review the course classification structure and verify it is correct.

**Priority:** P2 -- Nice to Have

**Acceptance Criteria:**
- Given I press the Print key: a print prompt screen appears asking whether to print
  everything or select specific entries.
- Given I choose the full listing: the report is submitted to run in the background. I receive
  a notification confirming the job has been queued.
- Given I choose selective entries: a selection screen opens where I tick the records to
  include. Only those entries are printed.
- Given either option completes: I am returned to the main entry screen (SCRN1).

**User Interface:**
Screen: Course Base Maintenance -- Print Prompt
*(Green-screen title: 'Course Base File Maintenance', DDS record format: SCRN2)*

A simple prompt with one instruction: press Enter to print the full file or Cmd05 to select
specific entries. The screen notes that the job will be submitted to batch. Cmd01 returns to
the main maintenance screen (SCRN1) without printing.

**Business Rules:** BR-019, BR-020

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Description:**
Before any course base maintenance can be performed, the system verifies that the IBM i user
profile is registered as a valid school user with an access level of at least 1.

**Business Impact:**
- Pass: SCRN1 (Course Base Maintenance screen) opens.
- Fail: The program exits silently. No error message is shown. The user is returned to the
  calling menu.

**Related Stories:** US-001

---

### BR-002: Access Level Minimum of 1 Required

**Description:**
Only school users with a registered access level of 1 or above may access this module. The
minimum level is a fixed setting in the program -- it cannot be changed without a code
modification.

**Business Impact:**
- Pass: User proceeds to SCRN1.
- Fail: User is turned away silently.

**Related Stories:** US-001

---

### BR-003 to BR-006: Hierarchical Parent-Before-Child Rule

**Description:**
A child-level classification record cannot be created or referenced unless all parent levels
already exist. The rules enforce top-down integrity:
- Sub-Base requires Base to exist.
- Category requires Base and Sub-Base to exist.
- Sub-Category requires Base, Sub-Base, and Category to exist.

**Business Impact:**
- Pass: The system proceeds to load or create the record on SCRN1 (Detail Mode).
- Fail: An error message is shown on SCRN1 and the user must correct the hierarchy numbers
  before proceeding.

**Related Stories:** US-002, US-003

---

### BR-007: Finance Major Account Must Exist in Finance System

**Description:**
If a Finance Major Account code is entered, the system checks that it exists in the General
Ledger accounts file. If it does not exist, the save is blocked and an error is displayed.

**Business Impact:**
- Pass: The account name is displayed alongside the code on SCRN1 for confirmation. Record
  can be saved.
- Fail: "Finance Major Account not valid, please check!" is shown on SCRN1. The user must
  correct or clear the field.

**Related Stories:** US-003
**Related Rules:** BR-008

---

### BR-008: Finance Major Account Mandatory for Top-Level Base Records

**Description:**
When a record is a top-level Base classification (Sub-Base, Category, and Sub-Category are
all zero), the Finance Major Account cannot be left blank. Every top-level Base must be
associated with a Finance Major Account.

**Business Impact:**
- Pass: Save proceeds normally.
- Fail: "Finance Major Account cannot be blank!" is shown on SCRN1. User must supply a valid
  account before saving.

**Related Stories:** US-003
**Related Rules:** BR-007

---

### BR-009: Status Code Must Be a Valid Reference Table Value

**Description:**
The Course Base Status code must correspond to a valid entry in the shared status code
reference table. Users may type a question mark in the status field on SCRN1 to open a
lookup popup showing all valid values. The status description is displayed alongside the code
after selection.

**Business Impact:**
- Pass: Status description is displayed on SCRN1 for confirmation.
- Fail: Status description remains blank.

**Related Stories:** US-003

---

### BR-013: Audit Trail Recorded on Every Save

**Description:**
Every time a record is saved from SCRN1, the system automatically records the school user
number and the current date and time as the "Updated By" audit trail. No extra action is
required from the user.

**Business Impact:**
- The audit trail is always accurate and cannot be bypassed.

**Related Stories:** US-004

---

### BR-015: Cancelling a New Record Cleans Up Automatically

**Description:**
If a new record was started on SCRN1 but the user cancels before saving, the system
automatically deletes the incomplete record. This prevents empty placeholder records from
remaining in the system.

**Business Impact:**
- The database remains clean with no orphan skeleton records.

**Related Stories:** US-004

---

### BR-016: Delete is Immediate and Permanent

**Description:**
Pressing Cmd24 on SCRN1 (Detail Mode) immediately and permanently removes the displayed
record from the system. No confirmation prompt is shown.

**Business Impact:**
- The record is gone immediately. There is no undo within this module.

**Related Stories:** US-005

> **Risk:** No dependency check is performed before deletion. See Section 11.

---

### BR-017: Page-Forward Wraps at End of File

**Description:**
When browsing with Page-Down on SCRN1, reaching the last record in the classification file
wraps back to the first record. The browse list is circular.

**Business Impact:**
- Users can browse continuously without hitting an end-of-file error.

**Related Stories:** US-002

---

### BR-018: Page-Back Wraps at Beginning of File

**Description:**
When browsing with Page-Up on SCRN1, reaching the first record wraps forward to the last
record. The browse list is circular in both directions.

**Business Impact:**
- Users can browse continuously without hitting a beginning-of-file error.

**Related Stories:** US-002

---

### BR-019: Full Listing Submitted to Background Queue

**Description:**
When the user presses Enter on SCRN2 (Print Prompt) to request the full Course Base listing,
the report is submitted to run as a background job. The user receives a notification message
confirming the submission and does not need to wait for the report to complete.

**Business Impact:**
- The user can continue working immediately after submitting the print job.

**Related Stories:** US-006
**Related Rules:** BR-020

---

### BR-020: Selective Print Uses Multi-Selection Subfile

**Description:**
When the user presses Cmd05 on SCRN2 (Print Prompt) to request selective printing, a
multi-selection screen opens where the user can tick individual classification records. Only
the ticked records are included in the printed report.

**Business Impact:**
- Users can produce targeted reports without printing the entire catalogue.

**Related Stories:** US-006
**Related Rules:** BR-019

---

## 5. Process Flow

**Trigger:** School administrator selects Option 1 (Course Base Maintenance) from the YMACA1
Course Administration menu.

**Preconditions:**
- The user must be signed on with a registered School User profile.
- Access level must be at least 1.

```mermaid
flowchart TD
  A[Select Option 1 from YMACA1 Menu]-->B[Security Check runs silently]
  B-->|Not authorised|C[Return to Menu - no message]
  B-->|Authorised|D[SCRN1 opens - Key Entry Mode]
  D-->E{User Action on SCRN1}
  E-->|Exit Cmd01|F[Return to YMACA1 Menu]
  E-->|Search Cmd03|G[Name Search Popup]-->D
  E-->|Print Cmd05|H[SCRN2 - Print Prompt opens]
  H-->|Enter - full listing|I[Full report submitted to batch]-->D
  H-->|Cmd05 - select|J[Multi-select screen]-->D
  H-->|Cmd01 - cancel|D
  E-->|Page Up or Down|K[Browse to next or previous record]-->D
  E-->|Enter with codes|L[Hierarchy validation on SCRN1]
  L-->|Parent missing|M[Error on SCRN1 - correct codes]-->D
  L-->|Valid|N{Record exists}
  N-->|No - new record|O[SCRN1 Detail Mode - blank fields]
  N-->|Yes - existing|P[SCRN1 Detail Mode - current data]
  O-->Q{User Action on SCRN1 Detail Mode}
  P-->Q
  Q-->|Cancel Cmd01 - new|R[Incomplete record cleaned up]-->D
  Q-->|Cancel Cmd01 - existing|D
  Q-->|Delete Cmd24|S[Record permanently removed]-->D
  Q-->|Accept Cmd07|T[Validation - Finance and Status on SCRN1]
  T-->|Invalid|U[Error shown on SCRN1]-->Q
  T-->|Valid|V[Record saved with audit trail]-->D
```

---

## 6. Validation Rules

| Rule | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Base Number | Must not be zero | Error: "Course Base number is invalid!" |
| V-002 | SCRN1 | Sub-Base Number (if entered) | Base must exist | Error: "Course Base number is invalid!" |
| V-003 | SCRN1 | Category Number (if entered) | Base and Sub-Base must exist | Error: "Sub-Base number is invalid!" |
| V-004 | SCRN1 | Sub-Category Number (if entered) | Base, Sub-Base, and Category must all exist | Error: "Category number is invalid!" |
| V-005 | SCRN1 | Finance Major Account (if entered) | Must exist in the General Ledger accounts file | Error: "Finance Major Account not valid, please check!" |
| V-006 | SCRN1 | Finance Major Account (top-level Base only) | Cannot be blank for Base-level records | Error: "Finance Major Account cannot be blank!" |
| V-007 | SCRN1 | Status Code | Must correspond to a valid entry in the status code reference table | No blocking error -- validated by reference table lookup |
| V-008 | SCRN1 | Short Name | If blank, automatically filled from the first 8 characters of the Description | No error -- silent default |

---

## 7. Data Entities

### Course Base Classification

**Business Definition:**
Holds the four-level classification hierarchy used to categorise all courses at Yamaha school
branches. Each record is a node in the hierarchy -- a Base, a Sub-Base, a Category, or a
Sub-Category. Maintained on SCRN1.

| Field | Description | Rule |
|---|---|---|
| Course Base Number | Top-level classification code | Mandatory -- must not be zero |
| Sub-Base Number | Second-level code | Zero if not applicable |
| Category Number | Third-level code | Zero if not applicable |
| Sub-Category Number | Fourth-level code | Zero if not applicable |
| Description | Full classification name (up to 40 characters) | No mandatory check -- blank is accepted |
| Short Name | Abbreviated name (up to 8 characters) | Defaults from Description if blank |
| Status Code | 1-character status | Must be a valid value from the status code reference table |
| Finance Major Account | Linked General Ledger account code | Mandatory for Base-level records; optional for lower levels |
| Created By | School User who created the record | Set automatically on SCRN1 -- not editable |
| Created Date and Time | When the record was first created | Set automatically on SCRN1 -- not editable |
| Updated By | School User who last saved the record | Updated automatically on every SCRN1 save |
| Updated Date and Time | When the record was last saved | Updated automatically on every SCRN1 save |

---

### School User

**Business Definition:**
The register of school staff authorised to use the school administration system. Used for
access control and audit trail display on SCRN1.

| Field | Description |
|---|---|
| User Number | Unique identifier for the school user |
| User Name | Display name shown in the audit trail on SCRN1 |

---

## 8. External Interfaces

### Programs Called by This Module

| Called Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication | Available (BIBASSRC/SCSRC) |
| SGM539 | Classification name search popup (from SCRN1 Cmd03) | Available (BIBASSRC/SCSRC) |
| SGM538 | Retrieve hierarchy descriptions for SCRN1 display | Available (BIBASSRC/SCSRC) |
| TBLF03 | Status code lookup popup (from SCRN1 status field) | Available (shared utilities library) |
| TBLF04 | Status code validation (from SCRN1) | Available (shared utilities library) |
| GL0083 | Finance Major Account search popup (from SCRN1 Cmd04) | Not found in source library -- see Section 11 |
| SGM540 | Batch print program for full listing (from SCRN2 Enter) | Available (BIBASSRC/SCSRC) |
| SGM542 | Multi-selection subfile for selective print (from SCRN2 Cmd05) | Available (BIBASSRC/SCSRC) |
| SBMPGM | Batch job submission utility | Not found in source library -- see Section 11 |
| MSGJOBQ | Batch job notification | Not found in source library -- see Section 11 |
| DATE10 | System date retrieval for SCRN1 header | Not found in source library |
| DAT507 | Date format conversion for SCRN1 audit trail | Not found in source library |

### Database Files Used

| File | Purpose | Access |
|---|---|---|
| SGMBSE | Course Base Master -- the central data store | Read, Create, Update, Delete (via SCRN1) |
| SCHUSR | School User register -- for audit trail name display on SCRN1 | Read only |
| TBLFLD | Shared reference table -- for status code lookup on SCRN1 | Read only |
| GLMAJR | General Ledger Major Accounts -- for finance account validation on SCRN1 | Read only |
| MENUCTL | System control data -- screen header on SCRN1 and SCRN2 | Read only |

---

## 9. Security and Authorization

The module uses a two-layer security model: IBM i sign-on plus School User profile validation.

| Action | Required Access | Screen | Notes |
|---|---|---|---|
| Open Course Base Maintenance | School User account with access level 1 or above | None (check is silent) | Enforced before SCRN1 is shown |
| Create, Edit, Delete records | Same as above -- no secondary elevation required | SCRN1 | Any authorised user can create, edit, or delete any record |
| Submit batch print report | Same as above | SCRN2 | No additional approval required |

> **Note:** Any user with the minimum access level can create, update, and delete any Course
> Base record, including top-level Base records with Finance Major Account assignments. There
> is no manager-level or supervisor-level override check. This should be reviewed during
> modernisation planning.

---

## 10. Error Messages

All error messages are displayed on SCRN1 (Course Base Maintenance screen).

| Message | When Shown | Screen |
|---|---|---|
| "Course Base number is invalid!" | Base number is zero or not found | SCRN1 |
| "Sub-Base number is invalid!" | Sub-Base number not found in system | SCRN1 |
| "Category number is invalid!" | Category number not found in system | SCRN1 |
| "Sub-Category number is invalid!" | Sub-Category number not found (defined but not currently triggered) | SCRN1 |
| "Finance Major Account not valid, please check!" | Finance account code not found in General Ledger | SCRN1 |
| "Finance Major Account cannot be blank!" | Base-level record saved without a Finance Major Account | SCRN1 |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What the Business Needs to Know | Affected Story |
|---|---|---|
| Delete without confirmation | When a classification is deleted from SCRN1, it is gone immediately with no 'Are you sure?' prompt. A mistaken delete cannot be undone from within the screen. | US-005 |
| No child-record check on delete | If a Base record is deleted from SCRN1 but it still has Sub-Base, Category, or Sub-Category records below it, those child records are left behind as orphans. The system does not warn about this. | US-005 |
| Finance Major Account search popup | The shortcut to search for Finance Major Account codes (SCRN1 Cmd04) comes from the General Ledger module (GL0083). If the GL module is not available, users must type the code directly. | US-003 |
| Full listing report (batch dependency) | The 'print full listing' option on SCRN2 depends on two shared batch utilities (SBMPGM, MSGJOBQ) that are not currently found in the source library. This option will not work until they are made available. | US-006 |
| Date display utilities | Date formatting utilities (DATE10, DAT507) used for the SCRN1 audit trail display are not in the source library. Without them, audit trail dates may appear in a raw numeric format. | US-003, US-004 |
| Plain-text passwords | The School User register stores passwords as plain text. This is a security risk for any modernisation or cloud migration. | US-001 |

---

## 12. Considerations for Modernisation

1. **Add a delete confirmation dialog.** The current behaviour on SCRN1 is an immediate,
   permanent delete with no warning.
2. **Protect against orphan records on delete.** When a parent classification is deleted from
   SCRN1, the system should either prevent the delete if child records exist, or offer to
   cascade-delete the entire subtree.
3. **Make access level configurable.** The minimum access level is currently a fixed value in
   the program code. It should be configurable through the security management screen without
   requiring a code change.
4. **Replace date utilities with built-in functions.** Date formatting for SCRN1 audit trail
   currently depends on external utility programs. Modern platforms handle dates natively.
5. **Clarify Finance Major Account requirement across hierarchy levels.** Currently mandatory
   only for Base-level records on SCRN1. Business owners should confirm whether lower levels
   should also require an account.
6. **Add supervisor-level approval for deletions.** Currently any authorised user can delete
   any record from SCRN1 without a secondary approval step.
7. **Encrypt or replace plain-text passwords.** The School User register stores passwords as
   plain text, which is a critical security concern.

---

*End of SGM537 Business Rules Wiki (Business View v2.1)*
*Source: BIBASSRC/SCSRC -- retrieved live from AS/400*
*DDS screen references confirmed from SGM537FM (record formats SCRN1, SCRN2)*
*Menu reference: Menu and Programs - 14122026 SCH.xlsx*
