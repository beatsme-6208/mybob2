# Opening Hours Header Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Opening Hours
Header Maintenance module (SGM534) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (header code entry), SCRN2 (header detail + audit trail) --
confirmed from live read of BIBASSRC/SCSRC/SGM534FM.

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

The Opening Hours Header Maintenance module allows authorised school staff to manage the
library of named Opening Hour schedules used by the school operations system. Each Opening
Hour schedule is identified by a 3-character code and a description. These codes are assigned
to School Operation Hour records to define the opening pattern for a school during a given
operational period.

This module handles the header record only (the code and its description). The time-slot
details for each schedule (which days, what start and end times, what type) are maintained in
a separate companion module launched directly from here (Cmd04 -- Detail Maintenance).

A key safety feature introduced in December 2003 prevents deletion of an Opening Hour code
that is currently in use by a School Operation Hour record.

| Property | Value |
|---|---|
| Module Name | Opening Hours Header Maintenance |
| Primary Program | SGM534 |
| Controller | SGM534CL |
| Screen File | SGM534FM |
| DDS Record Formats | SCRN1 (code entry), SCRN2 (detail + audit) |
| Primary Database File | SGMOPH -- Opening Hours Header |
| Related Files | SGMOPD (detail), SGMOPN (guard reference), SCHUSR (audit names) |
| Business Area | Music School Administration |

---

## 2. How to Access This Module

This module is accessed from the Opening Hours Administration menu. The exact menu option
number was not confirmed from source code. Access requires a registered School User account
with access level 1 or higher.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Opening Hours Administration menu |
| 3 | Select the Opening Hours Header Maintenance option |
| 4 | The system silently checks your School User registration and access level |
| 5 | If authorised, the Opening Hours Header Maintenance screen (SCRN1) opens |

---

## 3. User Stories

### US-001: Secure Access to Opening Hours Header Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open this module,
**so that** opening hour schedule data is protected from unauthorised changes.

**Business Rules Covered:** BR-001, BR-002

#### User Interface

No screen is shown during the access check. If the user passes, SCRN1 opens immediately.
If not, the system returns quietly to the calling menu. (green-screen title:
'Opening Hours Header Maintenance', DDS record format: SCRN1)

---

### US-002: Find the Right Opening Hour Schedule

**As a** School Administrator,
**I want to** locate a specific opening hour schedule by code, by searching, or by browsing,
**so that** I can quickly get to the record I need.

**Business Rules Covered:** BR-012, BR-013

#### Acceptance Criteria

- I can type the 3-character code directly and press Enter to open the record.
- I can press Cmd03 to open a search popup and select a code from a list.
- I can press the Roll-Up and Roll-Down keys to page through all codes one at a time.
- Rolling forward past the last record wraps back to the first. Rolling backward past the
  first wraps to the last.

#### User Interface

**Screen:** Opening Hours Header Maintenance (green-screen title: 'Opening Hours Header
Maintenance', DDS record format: SCRN1). The code entry field is on row 10. Roll keys and
Cmd03 search are available. Cmd01 exits the module.

---

### US-003: Create a New Opening Hour Schedule

**As a** School Administrator,
**I want to** create a new opening hour schedule with a code and description,
**so that** it can be assigned to schools for their operational periods.

**Business Rules Covered:** BR-003, BR-004, BR-007, BR-008, BR-009, BR-010

#### Acceptance Criteria

- I enter a code that does not yet exist and press Enter or Cmd07.
- The detail screen (SCRN2) opens with blank fields -- no audit trail is shown because
  this is a new record.
- I enter a description (up to 40 characters) and press Cmd07 to save.
- The system creates the record and records who created it and when.
- If I press Cmd01 instead of saving, no record is created and I return to SCRN1.

#### User Interface

**Screen:** Opening Hours Header Maintenance -- Detail (green-screen title: 'Opening Hour
Header Maintenance', DDS record format: SCRN2). The description field is on row 9. Audit
trail rows are hidden for new records. Cmd07 saves; Cmd01 cancels.

---

### US-004: Edit an Existing Opening Hour Schedule

**As a** School Administrator,
**I want to** update the description of an existing opening hour schedule,
**so that** the name accurately reflects the schedule's purpose.

**Business Rules Covered:** BR-007, BR-009, BR-011, BR-016, BR-017, BR-018

#### Acceptance Criteria

- I enter an existing code and press Enter. The detail screen shows the current description
  and the audit trail -- who last updated it, the date, and the time.
- I edit the description and press Cmd07 to save.
- The system updates the record and records who made this change and when.
- The audit trail on SCRN2 always shows the most recent update, not the original creator.
- If I press Cmd01, my changes are discarded and the original record is unchanged.

#### User Interface

**Screen:** Opening Hours Header Maintenance -- Detail (green-screen title: 'Opening Hour
Header Maintenance', DDS record format: SCRN2). The description field is editable on row 9.
The audit trail section shows Last Updated By (name and number), Last Updated Date, and Last
Updated Time on rows 12-13.

---

### US-005: Delete an Opening Hour Schedule

**As a** School Administrator,
**I want to** permanently remove an opening hour schedule that is no longer needed,
**so that** the schedule library stays clean and only contains relevant, active codes.

**Business Rules Covered:** BR-005, BR-006, BR-007

#### Acceptance Criteria

- I open an existing code and press Cmd24 on the detail screen.
- If the code is currently assigned to any School Operation Hour record, the system refuses
  the delete and shows an error. I must remove or reassign those records first.
- If the code is not in use, the system permanently removes the header record AND all
  associated time-slot detail records in one operation.
- There is no confirmation prompt. The delete is immediate.

#### User Interface

**Screen:** Opening Hours Header Maintenance -- Detail (green-screen title: 'Opening Hour
Header Maintenance', DDS record format: SCRN2). The 'Cmd 24 = Delete' action key is shown
in red at the bottom right. If the code is in use, an error message appears on row 21.

---

### US-006: Maintain Opening Hour Time Slots

**As a** School Administrator,
**I want to** open the detail maintenance screen for an opening hour schedule directly
from this module,
**so that** I can manage the day-by-day time slots without having to navigate to a
separate menu.

**Business Rules Covered:** BR-015

#### Acceptance Criteria

- With an opening hour code entered on SCRN1, I press Cmd04.
- The system validates the code exists and launches the detail time-slot maintenance module.
- When I finish and return, I am back at SCRN1 of this module.

#### User Interface

**Screen:** Opening Hours Header Maintenance (green-screen title: 'Opening Hours Header
Maintenance', DDS record format: SCRN1). The 'Cmd 04 = Mtd Details' key is shown in yellow
at row 22, column 37. If the code is blank or invalid, an error is shown instead.

---

### US-007: Print the Opening Hour Schedule Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of all opening hour schedules,
**so that** management can review the full schedule library on paper.

**Business Rules Covered:** BR-014

#### Acceptance Criteria

- I press Cmd05 on SCRN1. The system submits a batch job to print the full listing.
- I do not have to wait for the job to finish. I can continue working immediately.
- The listing shows all opening hour schedule codes and their descriptions.

#### User Interface

**Screen:** Opening Hours Header Maintenance (green-screen title: 'Opening Hours Header
Maintenance', DDS record format: SCRN1). The 'Cmd 05 = Print File' key is shown at row 22,
column 62.

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Only users with a registered School User account can open this module.

**Detail:** The CL controller (SGM534CL) calls SGM580 before showing any screen. SGM580
checks whether the IBM i user profile matches a registered School User record. If the check
fails, the program ends silently with no message to the user.

**Business Impact:**
- Pass: SCRN1 (Opening Hours Header Maintenance screen, DDS record format: SCRN1) opens.
- Fail: The program exits silently. No error message is shown. The user returns to the calling menu.

---

### BR-002: Access Level Minimum of 1 Required

**Rule:** The minimum access level required to use this module is 1.

**Detail:** The access level threshold is fixed in the program configuration. It cannot be
changed through a configuration screen -- a source code change and recompile are required.

**Business Impact:**
- Pass: User proceeds to the Opening Hours Header Maintenance screen (DDS record format: SCRN1).
- Fail: User is turned away silently.

---

### BR-003: Opening Hour Code Must Not Be Blank

**Rule:** The Opening Hour Code field cannot be blank when attempting to proceed to the
detail screen (SCRN2) or launch the detail maintenance module (Cmd04).

**Business Impact:**
- Fail: Error "Opening hour code must be entered." is shown on SCRN1. The user must enter a code before continuing.

---

### BR-004: Opening Hour Code Is a 3-Character Alphanumeric Code

**Rule:** The Opening Hour Code is exactly 3 characters. It is the unique identifier and
primary key for each opening hour schedule in the system.

**Business Impact:**
- The code must be 3 characters or fewer. The entry field on SCRN1 (DDS record format: SCRN1) enforces this limit.

---

### BR-005: Cannot Delete a Code in Use by School Operation Hours

**Rule:** An Opening Hour Code cannot be deleted if any School Operation Hour record
references it.

**Detail:** Before processing the delete, the system scans the School Operation Hour records
looking for any reference to the code being deleted. If a match is found, the delete is
blocked. This guard was added in a December 2003 modification.

**Business Impact:**
- Pass: The delete proceeds to remove the schedule header and all associated time-slot detail records.
- Fail: Error "Opening hour code exist in sch operation hour table." is shown on SCRN2. The user must remove the assignment from School Operation Hours first.

---

### BR-006: Deleting a Header Cascades to Delete All Detail Records

**Rule:** When an Opening Hour Header record is deleted, all associated Opening Hours Detail
records for that code are also automatically deleted in the same operation.

**Business Impact:**
- All time-slot detail entries for the schedule are permanently removed at the same time as the header. No confirmation is requested and no warning is shown.

---

### BR-007: Description Is Mandatory

**Rule:** The Description field must not be blank. A save attempt with a blank description
is rejected.

**Business Impact:**
- Fail: Error "Description must be entered." is shown on SCRN2. The user must supply a description before saving.

---

### BR-008: No Tentative Record Write

**Rule:** Unlike some other modules in this system, this module does NOT write a skeleton
placeholder record when the user enters a new code. The opening hour schedule record is only
written when the user presses Cmd07 (Accept) on SCRN2 and passes all validation checks.
Pressing Cmd01 on SCRN2 for a new code returns to SCRN1 with nothing written to the database.

**Business Impact:**
- The database remains clean. If a user starts creating a new schedule and then cancels, no incomplete record is left behind.

---

### BR-009: Update Audit Trail Recorded on Every Save

**Rule:** Every time a record is saved, the system automatically records the saving user's
registered number, the date, and the time. The user does not need to do anything extra.

**Business Impact:**
- The audit trail on SCRN2 (DDS record format: SCRN2) always reflects the most recent save, including who performed it and when.

---

### BR-010: Creation Audit Fields Set Once Only

**Rule:** The creation audit fields (created date, created time, created by user) are set
only when a new record is first saved. They are never overwritten on subsequent updates.

**Business Impact:**
- The original creator and creation date are permanently preserved, even after many subsequent edits. These are shown in the audit trail section of SCRN2 (DDS record format: SCRN2).

---

### BR-011: Last Updated User Name Resolved at Screen Load Time

**Rule:** The "Last Updated By" name shown on SCRN2 is not stored directly in the schedule
record. Only the user's registered number is stored. Each time SCRN2 is displayed for an
existing record, the system looks up the user's name from the School User register. If the
user account no longer exists, the number is shown instead of the name.

**Business Impact:**
- If a school user account is deleted from the register, the audit trail on SCRN2 (DDS record format: SCRN2) will show a number rather than a name for that historical entry.

---

### BR-012: Roll-Up Wraps from Last to First

**Rule:** When the user presses the Roll-Up key on SCRN1 and the last opening hour schedule
has been reached, the navigation wraps around to the first schedule.

**Business Impact:**
- Users can browse continuously through the full list without hitting an end-of-file error on SCRN1 (DDS record format: SCRN1).

---

### BR-013: Roll-Down Wraps from First to Last

**Rule:** When the user presses the Roll-Down key on SCRN1 and the beginning of the schedule
list has been reached, the navigation wraps around to the last schedule.

**Business Impact:**
- Users can browse continuously in both directions on SCRN1 (DDS record format: SCRN1) without hitting a beginning-of-file error.

---

### BR-014: Batch Print Submits SGM536 to Background Job Queue

**Rule:** Pressing Cmd05 on SCRN1 submits the opening hour schedule report to run as a
background job. The user is not blocked from continuing work while the report runs.

**Business Impact:**
- The user can continue using the module immediately after pressing Cmd05. The print job runs independently in the background.

---

### BR-015: Cmd04 Launches Detail Time-Slot Maintenance

**Rule:** Pressing Cmd04 on SCRN1 (with a valid Opening Hour Code entered) launches the
detail time-slot maintenance module. This allows the administrator to manage the individual
day, start time, end time, and opening type entries for the schedule without navigating to
a separate menu.

**Business Impact:**
- Pass: The detail maintenance screen opens and the user can manage time-slot entries.
- Fail (blank or invalid code): An error is shown on SCRN1 (DDS record format: SCRN1) and the detail screen does not open.

---

### BR-016: Dates Stored as Plain Numeric in YYYYMMDD Format

**Rule:** All audit trail dates are stored internally as 8-digit numeric values in
year-month-day order. The display on SCRN2 (DDS record format: SCRN2) shows them converted
to day-month-year format for readability.

**Business Impact:**
- In the event of a migration or data extract, audit trail date fields will appear as 8-digit numbers unless converted. The conversion depends on a shared date utility program.

---

### BR-017: Record Lock Held During SCRN2 Display

**Rule:** When SCRN2 (DDS record format: SCRN2) is displayed for an existing record, the
opening hour schedule record is held with a lock. The lock prevents another user from
updating the same record simultaneously. It is released when the user saves, deletes, or
cancels.

**Business Impact:**
- If a user opens a record for editing and their session terminates unexpectedly before saving or cancelling, the lock may not be released immediately and other users cannot edit that record until the lock clears.

---

### BR-018: Delete Requires No Confirmation

**Rule:** Pressing Cmd24 on SCRN2 (DDS record format: SCRN2) immediately removes the
schedule header and all associated time-slot detail records. The only check performed is
the School Operation Hour in-use guard (BR-005). No confirmation prompt is shown.

**Business Impact:**
- A deletion cannot be undone from within this module. Business owners should be aware that the delete is permanent and immediate.

---

## 5. Process Flow

1. A school administrator selects the Opening Hours Header Maintenance option from the menu.
2. The system silently checks the user's School User account and access level.
   - If not authorised: the program ends immediately and the user returns to the calling menu with no message.
   - If authorised: the Opening Hours Header Maintenance screen opens (DDS record format: SCRN1).
3. On SCRN1, the user can:
   - **Cmd01 (Return):** Exit the module and return to the menu.
   - **Cmd03 (Search):** Open a name-based search popup. Selecting an entry fills in the Opening Hour Code on SCRN1.
   - **Cmd04 (Detail):** With a valid Opening Hour Code entered, launch the detail time-slot maintenance module. Returns to SCRN1 when finished.
   - **Cmd05 (Print):** Submit the full opening hour schedule listing to run as a background print job. Returns to SCRN1 immediately.
   - **Roll-Up / Roll-Down:** Page forward or backward through all schedules. The list wraps at both ends.
   - **Enter or Cmd07:** Proceed to the detail screen (SCRN2) for the entered code.
4. On Enter / Cmd07, the system looks up the entered Opening Hour Code.
   - If the code is blank: an error is shown on SCRN1 and the user must enter a code.
   - If the code is found (existing record): SCRN2 opens showing the description and audit trail. The record is locked while SCRN2 is displayed.
   - If the code is not found (new record): SCRN2 opens with blank fields. No record is written at this point.
5. On SCRN2 (DDS record format: SCRN2), the user can:
   - **Cmd01 (Cancel):** Discard changes and return to SCRN1. If an existing record was locked, the lock is released.
   - **Cmd24 (Delete):** Scan School Operation Hour records for any reference to this code.
     - If the code is in use: error "Opening hour code exist in sch operation hour table." is shown. Delete is blocked.
     - If the code is not in use: the schedule header and all associated time-slot detail records are permanently removed. Returns to SCRN1.
   - **Enter / Cmd07 (Save):** Validate the description is not blank.
     - If description is blank: error "Description must be entered." is shown. The user must supply a description.
     - If valid, new record: the opening hour schedule is created with a full creation and update audit trail. Returns to SCRN1.
     - If valid, existing record: the schedule description is updated and the update audit trail is refreshed. Returns to SCRN1.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Opening Hour Code (Enter or Cmd07) | Must not be blank | "Opening hour code must be entered." |
| V-002 | SCRN1 | Opening Hour Code (Cmd04) | Must not be blank | "Opening hour code must be entered." |
| V-003 | SCRN1 | Opening Hour Code (Cmd04) | Must exist as an opening hour schedule | "Opening hour code is not valid." |
| V-004 | SCRN2 | Description | Must not be blank | "Description must be entered." |
| V-005 | SCRN2 | Opening Hour Code (Cmd24 delete) | Must not be referenced by any School Operation Hour record | "Opening hour code exist in sch operation hour table." |

---

## 7. Data Entities

### Opening Hours Header

**Purpose:** The central data store. Each record is one named opening hour schedule.
Maintained on SCRN2 (DDS record format: SCRN2).

| Business Field Name | Description | Rule |
|---|---|---|
| Opening Hour Code | 3-character unique identifier for the schedule | Mandatory; entered on SCRN1 (DDS record format: SCRN1); must be unique |
| Description | Full name of the schedule (up to 40 characters) | Mandatory; entered and edited on SCRN2 (DDS record format: SCRN2) |
| Created Date | Date the record was first saved (stored internally as year-month-day) | Set automatically on first save only; shown on SCRN2 audit trail |
| Created Time | Time the record was first saved | Set automatically on first save only; shown on SCRN2 audit trail |
| Created By | School User who first saved the record | Set automatically on first save; shown by name on SCRN2 audit trail |
| Updated Date | Date of the most recent save | Updated automatically on every save; shown on SCRN2 audit trail |
| Updated Time | Time of the most recent save | Updated automatically on every save; shown on SCRN2 audit trail |
| Updated By | School User who performed the most recent save | Updated automatically on every save; name resolved from School User register and shown on SCRN2 audit trail |

### Opening Hours Detail

**Purpose:** Contains the individual day, start time, end time, and type entries for each
schedule. Not edited in this module directly -- maintained via the detail time-slot
maintenance module (Cmd04). All detail records for a schedule are removed automatically
when the schedule header is deleted.

| Business Field Name | Description | Rule |
|---|---|---|
| Opening Hour Code | Links this detail entry to its parent schedule | Must match a schedule header |
| Day Code | Identifies the day of the week (1-character code) | Validated against the shared reference table in the detail maintenance module |
| Start Time | Opening start time in HHMM format | Part of the unique key for this detail entry |
| End Time | Opening end time in HHMM format | Stored alongside start time |
| Opening Hour Type | Classifies the type of opening (1-character code) | Validated against the shared reference table in the detail maintenance module |

### School User

**Purpose:** Register of authorised school staff. Used for access control (via the
authentication gate) and to resolve user identifiers into display names for the audit
trail shown on SCRN2.

| Business Field Name | Description |
|---|---|
| User Number | Unique identifier for the school user; stored in audit trail fields |
| User Name | Display name shown in the "Last Updated By" section of SCRN2 (DDS record format: SCRN2) |
| Password | Stored as plain text -- this is a critical security risk (see Section 11) |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School User authentication gate (MINLVL=1) | Available (BIBASSRC/SCSRC) |
| DATE10 | Retrieve current date with century | Available (BIBASSRC/CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (BIBASSRC/CTLSRC) |
| SGM547 | Opening hour code search popup (CF03) | Available (BIBASSRC/SCSRC) |
| SGM535 | Detail time-slot maintenance (CF04) | Available (BIBASSRC/SCSRC) |
| SBMPGM | Batch job submission (Cmd05 print) | Available (BIBASSRC/CTLSRC) |
| DEV500 | Record lock handler (called by SGM535, not SGM534) | Missing from BIBASSRC |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SGMOPH | SCSRC | Read/Write/Update/Delete | Primary entity; auto-locked on edit |
| SGMOPD | SCSRC | Delete (cascade only) | No reads or writes -- only cascade delete |
| SGMOPN | SCSRC | Read (guard) | Sequential read to check if code is in use |
| SCHUSR | SCSRC | Read | Audit name resolution only |
| MENUCTL | CTLSRC | Read | Screen header data |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | SGM580 called with MINLVL=1 from SGM534CL |
| Access level | Hardcoded as 1 in SGM534CL; requires source change to modify |
| Record locking | The opening hour schedule record is locked while SCRN2 is displayed; released on save, delete, or cancel |
| Delete protection | The in-use check covers School Operation Hour records only -- no other referential checks are performed |
| No confirmation on delete | Cmd24 on SCRN2 immediately removes the schedule header and all associated time-slot detail records |
| Password storage | The School User register stores passwords as plain text -- this is a system-wide security risk, not specific to this module |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 12 elements, 60 characters each).

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Opening hour code must be entered." | Opening Hour Code is blank on SCRN1 when Enter, Cmd04, or Cmd07 is pressed | SCRN1 row 19 |
| ERR,2 | "Description must be entered." | Description is blank on SCRN2 when saving | SCRN2 row 21 |
| ERR,3 | "Opening hour code is not valid." | Cmd04 pressed with a code that does not exist as a schedule | SCRN1 row 19 |
| ERR,4 | "Opening hour code exist in sch operation hour table." | Cmd24 (delete) pressed for a schedule that is assigned to a School Operation Hour record | SCRN2 row 21 |

> **Note:** ERR,4 contains a grammatical error ("exist" should be "exists"). This is preserved
> verbatim as it appears in the source code and in the running system.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No delete confirmation | Pressing Cmd24 on SCRN2 immediately and permanently deletes the header record and ALL associated time-slot detail records. There is no 'Are you sure?' prompt and no undo. | BR-006, BR-018 |
| Delete guard checks School Operation Hours only | The in-use check only covers School Operation Hour records. If other parts of the system reference an Opening Hour Code, those references are not checked before deletion. Removing a code could leave other records with an invalid reference. | BR-005 |
| No cascade-delete warning | When a schedule is deleted, all associated time-slot detail entries are silently removed at the same time. The user is not warned that these detail entries exist or will be removed. | BR-006 |
| Minimum access level hardcoded | MINLVL=1 is a fixed value in the source code. Raising or lowering the security threshold requires a programmer to edit and recompile SGM534CL. | BR-002 |
| DEV500 missing from BIBASSRC | The record lock handler (DEV500) is called by SGM535 (detail maintenance). It was not found in BIBASSRC. This may cause issues if SGM535 is compiled or migrated independently. | External -- affects SGM535 |
| Date utilities are shared dependencies | DATE10 and DAT507 are in BIBASSRC/CTLSRC, not in SCSRC. If the target migration environment does not include CTLSRC utilities, date display and storage will not work. | BR-016 |
| Grammar error in error message | ERR,4 reads "Opening hour code exist in sch operation hour table." -- "exist" should be "exists". This is a cosmetic defect in the user interface. | BR-005 |

---

## 12. Considerations for Modernisation

1. **Add a delete confirmation dialog.** The current behaviour deletes immediately with
   no warning. A modern implementation should present an 'Are you sure?' confirmation,
   especially since cascade deletion of all detail time-slots occurs silently.

2. **Expand the delete guard.** The current guard only checks School Operation Hour records. A complete guard
   should check all files that may reference an Opening Hour Code before allowing deletion.

3. **Show cascade-delete count.** When a code is about to be deleted, show the user how
   many detail time-slot records will also be removed, so they can make an informed decision.

4. **Make access level configurable.** MINLVL=1 is currently hardcoded. This should be
   a settable parameter in the security configuration, not a compile-time constant.

5. **Replace date utilities with built-in functions.** DATE10 and DAT507 are external
   shared utilities. Modern IBM i RPG IV handles date formats natively using the DATE data
   type and built-in functions, eliminating these external dependencies.

6. **Address plain-text password storage in the School User register.** This is a
   system-wide risk and not specific to this module, but any modernisation effort should
   include a plan to replace plain-text passwords with securely hashed credentials.

7. **Fix the grammatical error in ERR,4.** Change "Opening hour code exist in sch
   operation hour table." to "Opening hour code exists in school operation hour table."

---

*End of SGM534 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGM534FM.dspf*
*Business rules traced to local source: SGM534.rpg, SGM534CL.clp, SGMOPH.pf, SGMOPD.pf, SGMOPN.pf*
*Document standard: Business View v2 | December 2026*
