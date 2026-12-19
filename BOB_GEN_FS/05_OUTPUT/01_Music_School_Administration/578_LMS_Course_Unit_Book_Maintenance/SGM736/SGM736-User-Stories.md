# LMS Course Unit Book Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LMS Course Unit Book
Maintenance module (SGM736CL/SGM736) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that I
get a business outcome. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | LMS Course Unit Book Maintenance |
| Module No | S578 |
| Primary Program | SGM736 |
| Controller | SGM736CL |
| Menu | Music School Administration (exact option number: Unable to determine from source code) |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='SGM736') |
| Business Area | Music School Administration -- LMS Interface |
| Primary Users | School Administrators, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM736CL.CLP, SGM736.RPG, SGM736FM.DSPF (staged); MENUPRF.pf, SCHUSR.pf (shared staging) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a
distinct business theme within the LMS Course Unit Book Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding and Browsing Records | US-002 | Locating the right LMS Course Unit Book |
| Epic 3: Maintaining LMS Course Unit Book Data | US-003, US-004, US-005 | Creating, editing books and controlling status |
| Epic 4: Reporting | US-006 | Producing printed listings |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu
option number is not confirmed from source code. Access is subject to the School User
security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number: Unable to determine from source code) | SGM736CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the LMS Course Unit Book Maintenance module and
what happens when access is verified before the screen appears.

---

### US-001 | Secure Access to LMS Course Unit Book Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open the LMS Course Unit
Book Maintenance module,
**so that** the LMS course unit book data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the LMS Course Unit Book Maintenance module, when the
  system checks the user's identity against the registered School Users with minimum
  access level 1 for program 'SGM736', then only authorised users are allowed in.
  Everyone else is turned away before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1) opens
  and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access
level 1 applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date
user accounts and access levels. If the user register is unavailable, no one can open
this module.

#### User Interface

No screen is presented to the user during the access check. The check runs silently in
the background before any screen is displayed. If the user passes, the entry screen
opens immediately. (green-screen title: 'LMS Course Unit Book Maintenan- ce    ', DDS
record format: SCRN1)

---

## Epic 2: Finding and Browsing Records

This epic covers how a School Administrator locates the LMS Course Unit Book record they
want to work with.

---

### US-002 | Find and Browse LMS Course Unit Books

**As a** School Administrator,
**I want to** quickly find a specific LMS Course Unit Book -- either by typing in the
LMS Course Unit ID and Start Month, searching from a popup, or paging through the list
with the roll keys,
**so that** I can get to the book record I need without wasting time, regardless of
whether I remember the exact ID and month.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the ID and month: I can type the 8-character LMS Course Unit ID and the
  Start Month (1 to 10) into the entry screen and press Enter; the system loads that
  book into the detail screen.
- Given I type a blank ID and press Enter: the system shows "LMS course unit ID must be
  entered." and stays on the entry screen.
- Given I type an ID that is not in the LMS Course Unit Master and press Enter: the
  system shows "LMS course unit ID does not exist in LMS Course Unit Master." and stays
  on the entry screen.
- Given I type an ID + Start Month that has no book record yet and press Enter: the
  system shows "LMS course unit book already exist." (a confusing message -- it is
  shown when the book does NOT exist) and I use Cmd09 to create the new book instead.
- Given I type a Start Month outside 1..10 and press Enter: the system shows "Start
  month must be between 1 and 10." and stays on the entry screen.
- Given I do not know the ID: I can press Cmd03 to open the LMS Course Unit Book search
  popup, browse, and select a book; the system fills in both the ID and the Start
  Month for me.
- Given I want to browse: I can page forward or backward through all book records one
  at a time using the Roll-Up and Roll-Down keys. The list wraps around at the
  beginning and the end.
- Given I press the Exit key at any time on the entry screen: the module closes and I
  return to the menu.

**Business Rules Covered:** BR-004 (course unit must exist), BR-005 (Start Month 1..10),
BR-006 (new record via Cmd09 only; mismatched not-found message), BR-017 (roll keys
wrap at both ends), BR-019 (Cmd03 search popup)

#### User Interface

**Screen:** LMS Course Unit Book entry (green-screen title: 'LMS Course Unit Book
Maintenan- ce    ', DDS record format: SCRN1). A full-screen form (24 rows x 80
columns) with the system name and current date/time in the header. The body shows two
entry fields: LMS Course Unit ID (8 characters, underlined) on row 10 and Start Month
(2 digits, zero-decimal) on row 12. Available action keys at the bottom: Cmd01
(Return), Cmd03 (Search LMS CrseUnit Book), Cmd05 (Print File), Cmd07 (Accept), Cmd09
(Add Rec), and the roll keys to page.

---

## Epic 3: Maintaining LMS Course Unit Book Data

This epic covers the core business activities of creating new LMS Course Unit Book
records, editing them, and controlling their active/inactive status.

---

### US-003 | Create a New LMS Course Unit Book

**As a** School Administrator,
**I want to** create a new LMS Course Unit Book for an existing LMS Course Unit ID and
a Start Month, with a Book # and a Blue Print,
**so that** the LMS has a book record for this course unit term.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add Rec) on the entry screen: the ID and Start Month are
  blanked and the detail screen opens in new-record mode with blank fields and no audit
  trail shown.
- Given I enter a new (not yet existing) LMS Course Unit ID (valid or via the Cmd03
  search popup), a Start Month between 1 and 10, a Book #, and a Blue Print, then press
  Cmd07: the system creates the book with status Active, and records who created it and
  when.
- Given I try to use an ID + Start Month that already has a book: the system shows "LMS
  course unit book already exist." and I must choose a different combination.
- Given I leave the Book # or Blue Print blank, enter an invalid course unit, or use a
  Start Month outside 1..10: the system shows the matching error and waits for me to
  correct it before saving.
- Given I type '?' in the status field on a new record: the status is not used -- new
  books are always saved with status Active.
- Given I press Cmd01 (Return) instead of saving: nothing is created and I return to
  the entry screen.

**Business Rules Covered:** BR-003 (ID + Start Month key), BR-004 (valid course unit),
BR-005 (Start Month range), BR-007 (Book # mandatory), BR-008 (Blue Print mandatory),
BR-009 (no internal spaces in Blue Print), BR-010 (status forced Active on creation)

#### User Interface

**Screen:** LMS Course Unit Book detail (green-screen title: 'LMS Course Unit Book
Maintenance   ', DDS record format: SCRN2). Fields: Course Unit ID (row 4, underlined
in new mode) with the course unit description shown in yellow on row 5, Start Month
(row 7), Book # (row 9), Blue Print (row 12, 40 characters), Status (row 14) with a
'?' hint and the status description shown in pink. The audit trail section (rows 17-18)
is hidden for new records. Cmd07 saves; Cmd01 cancels. Cmd03 on this screen opens the
LMS Course Unit ID search popup (new-record mode only).

---

### US-004 | Edit an Existing LMS Course Unit Book

**As a** School Administrator,
**I want to** update the Book #, Blue Print, or status of an existing book,
**so that** the book data stays accurate as courses change.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter an existing ID + Start Month and press Enter: the detail screen shows
  the current Book #, Blue Print, status (with its description), the course unit
  description, and the audit trail -- who last updated it, the date, and the time.
- Given I edit the Book #, Blue Print, or status and press Cmd07: the system saves the
  change, records who made this update and when, and writes a change log entry with
  before and after images.
- Given I press Cmd01: my changes are discarded and the original book is unchanged; the
  record lock is released.
- Given another user already has the same book open for editing: the system prompts me
  to determine who is using the record before continuing; I may return to the entry
  screen or retry.
- Given I try to change the LMS Course Unit ID or Start Month of an existing book: the
  key fields are not editable in existing-record mode; to re-key a book I must create a
  new one and retire the old one.

**Business Rules Covered:** BR-003 (key fields fixed), BR-007 (Book # mandatory),
BR-008 (Blue Print mandatory), BR-009 (Blue Print spaces), BR-013 (update audit
recorded), BR-014 (user number from menu preference), BR-015 (change log written),
BR-016 (record lock protection)

#### User Interface

**Screen:** LMS Course Unit Book detail (green-screen title: 'LMS Course Unit Book
Maintenance   ', DDS record format: SCRN2). The Course Unit ID (row 4) and Start Month
(row 7) are displayed, not editable, for existing books. The Book # (row 9), Blue Print
(row 12), and Status (row 14, with '?' hint) are editable. The audit trail section
shows Last Updated By (user number and name), Last Updated Date, and Last Updated Time
on rows 17-18. Cmd07 saves; Cmd01 cancels and releases the record lock.

---

### US-005 | Control the Book Status

**As a** School Administrator,
**I want to** set a book Active or Inactive, with the valid values validated against
the shared status reference,
**so that** obsolete books can be retired without being deleted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I clear the status and press Cmd07 on an existing book: the system shows
  "Status  must be 'A'- Active or 'I' - Inactive." and I must enter a status.
- Given I enter an invalid status value and press Cmd07: the system shows the same
  status error and I must correct it.
- Given I enter '?' in the status field and press Cmd07: the system fills the field
  with the first valid status value and validates it.
- Given I set the status to 'I' (Inactive) and press Cmd07: the system saves the book
  with status Inactive (there is no additional guard in this module -- the guard
  preventing inactivation of a course unit that still has active books sits in the
  sibling S577 module when inactivating the parent course unit record).

**Business Rules Covered:** BR-010 (new books forced Active), BR-011 (valid status on
update, '?' auto-fill)

**Important Note for Business Owners:** The status values are validated against the
shared reference table 'SZSTSF' at run time; the error message indicates the expected
values are 'A' (Active) and 'I' (Inactive).

#### User Interface

**Screen:** LMS Course Unit Book detail (green-screen title: 'LMS Course Unit Book
Maintenance   ', DDS record format: SCRN2). The Status field is on row 14 with a '?'
hint and the status description shown in pink alongside. If the status save is blocked,
an error message appears on row 21.

---

## Epic 4: Reporting

This epic covers how staff produce printed listings of LMS Course Unit Book records.

---

### US-006 | Print the LMS Course Unit Book Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of the LMS Course Unit Book records,
**so that** management can review the book library on paper and verify it is correct
and up to date.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 (Print File) on the entry screen: the system submits a batch job
  to print the LMS Course Unit Book listing (report program SGM737).
- Given the job is submitted: I do not have to wait for it to finish. I can continue
  working immediately.
- Given the report runs: it shows the LMS Course Unit Book records.

**Business Rules Covered:** BR-018 (batch print submits SGM737 to background via
SBMPGM)

**Note for Business Owners:** The print function depends on a shared batch job
submission utility (SBMPGM) and the report program SGM737 (documented in S585). If
these are not available in the target environment, the print function will not work.

#### User Interface

**Screen:** LMS Course Unit Book entry (green-screen title: 'LMS Course Unit Book
Maintenan- ce    ', DDS record format: SCRN1). The 'Cmd 05 = Print File' action key is
shown at row 22.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of
these when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Creation date not recorded | New books have a zero creation date (only creation time and created-by are set). The creation audit is incomplete. | US-003 |
| ERR,2 text mismatch on entry screen | Pressing Enter with an ID + month that has no book shows "LMS course unit book already exist." (shown when the book does NOT exist). Confusing but not blocking. | US-002 |
| Lock prompt message mismatch | The record-lock prompt shows a message that refers to Cmd 05 / printing, which is confusing. | US-004 |
| No delete function | Books can be created and updated but never deleted; obsolete books must be set Inactive. | US-004, US-005 |
| Change log key omits Start Month | The change log key is the LMS Course Unit ID only; books of the same course unit with different start months share the log key. | US-003, US-004 |
| ADD log image in before-image slot | For new books the record image goes into the before-image position with a blank after image; tools consuming the change log must handle both layouts. | US-003 |
| Start Month limited to 1..10 | Start Months 11-12 are rejected by hardwired validation. | US-002, US-003 |
| User number 0 for unmapped users | Users without a Menu User Preference record get audit entries with user number 0. | US-004 |
| Minimum access level is hardcoded | The required access level is set in the controller source. Changing it requires a code change. | US-001 |
| Plain-text passwords in the user register | User passwords are stored as plain text in the School User Master. System-wide security risk. | US-001 |
| SLMCCB write path not fully confirmed | The staged file specs define the logical file SLMCCBL1 for update, while the write/update operations reference the physical file SLMCCB (no file spec staged). The intended write path is Unable to determine from source code. | US-003, US-004 |

---

## Considerations for Modernisation

1. **Fix the creation audit.** Populate created date (and created by/time consistently)
   on new books so the audit trail is complete from first save.

2. **Fix the entry-screen not-found message.** It should say the book does not exist
   (or offer to create it), not "LMS course unit book already exist."

3. **Fix the record-lock prompt message.** It should say the record is in use by
   another user, not refer to Cmd 05.

4. **Include the Start Month in the change log key** so books of the same course unit
   are distinguishable in the audit log.

5. **Normalise the change log image layout** (ADD currently uses the before-image slot
   only).

6. **Add a guarded delete or void function.** Currently obsolete books can only be
   deactivated.

7. **Make the access level configurable.** MINLVL=1 is currently a fixed setting in
   the controller source.

8. **Replace shared date and reference-table utilities** with built-in or consolidated
   services to remove the DATE10, DAT507, TBLF03/TBLF04, DEV500, CHG001, and SBMPGM
   dependencies.

9. **Address plain-text password storage.** This is a system-wide risk. Any
   modernisation effort must replace plain-text passwords with securely hashed
   credentials.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\SGM736FM.DSPF*
