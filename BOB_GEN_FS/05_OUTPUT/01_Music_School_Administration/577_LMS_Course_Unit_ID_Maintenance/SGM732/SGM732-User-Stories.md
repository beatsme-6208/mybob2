# LMS Course Unit ID Maintenance
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the LMS Course Unit ID
Maintenance module (SGM732CL/SGM732) from the perspective of the people who use it. Stories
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
| Module | LMS Course Unit ID Maintenance |
| Module No | S577 |
| Primary Program | SGM732 |
| Controller | SGM732CL |
| Menu | Music School Administration (exact option number: Unable to determine from source code) |
| Access Level | School User, minimum level 1 (SGM580, PRGNM='SGM732') |
| Business Area | Music School Administration -- LMS Interface |
| Primary Users | School Administrators, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SGM732CL.CLP, SGM732.RPG, SGM732FM.DSPF (staged); SGMCCU.pf, MENUPRF.pf, SCHUSR.pf (shared staging) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics. Each epic covers a distinct
business theme within the LMS Course Unit ID Maintenance module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Finding and Browsing Records | US-002 | Locating the right LMS Course Unit ID |
| Epic 3: Maintaining LMS Course Unit ID Data | US-003, US-004, US-005 | Creating, editing records and controlling status |
| Epic 4: Reporting | US-006 | Producing printed listings |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number is not confirmed from source code. Access is subject to the School User security
check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number: Unable to determine from source code) | SGM732CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the LMS Course Unit ID Maintenance module and what
happens when access is verified before the screen appears.

---

### US-001 | Secure Access to LMS Course Unit ID Maintenance

**As a** School Administrator,
**I want to** be sure that only authorised school staff can open the LMS Course Unit ID
Maintenance module,
**so that** the LMS course unit mapping data is protected from unauthorised changes.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the LMS Course Unit ID Maintenance module, when the system
  checks the user's identity against the registered School Users with minimum access level
  1 for program 'SGM732', then only authorised users are allowed in. Everyone else is
  turned away before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1) opens and
  the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and
  the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level 1 applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date user
accounts and access levels. If the user register is unavailable, no one can open this module.

#### User Interface

No screen is presented to the user during the access check. The check runs silently in the
background before any screen is displayed. If the user passes, the entry screen opens
immediately. (green-screen title: 'LMS Course Unit Maintenance-', DDS record format: SCRN1)

---

## Epic 2: Finding and Browsing Records

This epic covers how a School Administrator locates the LMS Course Unit ID record they want
to work with.

---

### US-002 | Find and Browse LMS Course Unit IDs

**As a** School Administrator,
**I want to** quickly find a specific LMS Course Unit ID -- either by typing in the 8-character
ID, searching from a popup, or paging through the list with the roll keys,
**so that** I can get to the record I need without wasting time, regardless of whether I
remember the exact ID.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I know the ID: I can type the 8-character LMS Course Unit ID into the entry screen
  and press Enter; the system loads that record into the detail screen.
- Given I type a blank ID and press Enter: the system shows "LMS course unit ID must be
  entered." and stays on the entry screen.
- Given I type an ID that does not exist and press Enter: the system shows "LMS course unit
  ID does not exist." and stays on the entry screen.
- Given I do not know the ID: I can press Cmd03 to open the search popup, browse, and
  select an ID; the system fills in the ID for me.
- Given I want to browse: I can page forward or backward through all records one at a time
  using the Roll-Up and Roll-Down keys. The list wraps around at the beginning and the end.
- Given I press the Exit key at any time on the entry screen: the module closes and I return
  to the menu.

**Business Rules Covered:** BR-005 (ID must not be blank), BR-017 (roll keys wrap at both
ends), BR-019 (Cmd03 search popup)

#### User Interface

**Screen:** LMS Course Unit ID entry (green-screen title: 'LMS Course Unit Maintenance-',
DDS record format: SCRN1). A full-screen form (24 rows x 80 columns) with the system name
and current date/time in the header. The body shows one entry field: LMS Course Unit ID
(8 characters, underlined) on row 10. Available action keys at the bottom: Cmd01 (Return),
Cmd03 (Search LMS Course Unit), Cmd05 (Print File), Cmd07 (Accept), Cmd09 (Add Rec), and
the roll keys to page.

---

## Epic 3: Maintaining LMS Course Unit ID Data

This epic covers the core business activities of creating new LMS Course Unit ID records,
editing them, and controlling their active/inactive status.

---

### US-003 | Create a New LMS Course Unit ID

**As a** School Administrator,
**I want to** create a new LMS Course Unit ID mapped to a Course Unit, with a description,
abbreviation, class type, and status,
**so that** the LMS can reference this course unit.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd09 (Add Rec) on the entry screen: the ID is blanked and the detail
  screen opens in new-record mode with blank fields and no audit trail shown.
- Given I enter a new (not yet existing) 8-character ID, a description, a valid Course
  Unit, an abbreviation, a valid LMS class type, and a status, then press Cmd07: the
  system creates the record and records who created it and when.
- Given I try to use an ID that already exists: the system shows "LMS course ID already
  exist." and I must choose a different ID.
- Given I leave any mandatory field blank or enter an invalid Course Unit, class type, or
  status: the system shows the matching error and waits for me to correct it before saving.
- Given I press Cmd01 (Return) instead of saving: nothing is created and I return to the
  entry screen.

**Business Rules Covered:** BR-003 (8-char unique ID), BR-004 (new record via Cmd09 only),
BR-005 (ID not blank), BR-006 (description mandatory), BR-007 (valid course unit), BR-008
(abbreviation mandatory), BR-009 (valid class type), BR-010 (valid status)

#### User Interface

**Screen:** LMS Course Unit detail (green-screen title: 'LMS Course Unit Maintenance-
e     ', DDS record format: SCRN2). Fields: Course Unit ID (row 4, turquoise in new mode),
Description (row 6, green), Course Unit (row 8, blue) with course unit number and
description shown read-only, Abbreviation (row 10, green), LMS Class Type (row 12, with a
'?' hint and description read-only), Status (row 14, with a '?' hint and description read-
only). The audit trail section (rows 17-18) is hidden for new records. Cmd07 saves; Cmd01
cancels. Cmd03 on this screen opens the Course Unit search popup.

---

### US-004 | Edit an Existing LMS Course Unit ID

**As a** School Administrator,
**I want to** update the description, Course Unit mapping, abbreviation, class type, or
status of an existing record,
**so that** the mapping stays accurate as courses change.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter an existing ID and press Enter: the detail screen shows the current
  description, course unit, abbreviation, class type, status, and the audit trail -- who
  last updated it, the date, and the time.
- Given I edit any field and press Cmd07: the system saves the change, records who made
  this update and when, and writes a change log entry with before and after images.
- Given I press Cmd01: my changes are discarded and the original record is unchanged; the
  record lock is released.
- Given another user already has the same record open for editing: the system prompts me to
  determine who is using the record before continuing; I may return to the entry screen or
  retry.

**Business Rules Covered:** BR-013 (update audit recorded), BR-014 (user number from menu
preference), BR-015 (change log written), BR-016 (record lock protection)

#### User Interface

**Screen:** LMS Course Unit detail (green-screen title: 'LMS Course Unit Maintenance-
e     ', DDS record format: SCRN2). All fields are editable (green/turquoise/blue). The
audit trail section shows Last Updated By (user number and name), Last Updated Date, and
Last Updated Time on rows 17-18. Cmd07 saves; Cmd01 cancels and releases the record lock.

---

### US-005 | Prevent Inactivating a Course Unit With Active Books

**As a** School Administrator,
**I want to** be stopped from setting a record Inactive while an Active LMS Course Unit
Book still references it,
**so that** active LMS course unit books are never left pointing at an inactive course
unit.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I set the status to 'I' (Inactive) and press Cmd07: when an Active LMS Course Unit
  Book record exists for this LMS Course Unit ID, then the system shows "Active LMS cours
  unit book exist, not allow to set inactive." and I cannot save the Inactive status.
- Given I set the status to 'I' and no Active LMS Course Unit Book exists: the system saves
  the record with status Inactive.
- Given I set the status to 'A' (Active): no book guard applies and the save proceeds
  normally (subject to the other validations).

**Business Rules Covered:** BR-011 (cannot set Inactive while an Active book exists)

**Important Note for Business Owners:** The guard only checks LMS Course Unit Book records
with status 'A'. If the LMS Course Unit ID is referenced anywhere else in the system, those
references are not checked.

#### User Interface

**Screen:** LMS Course Unit detail (green-screen title: 'LMS Course Unit Maintenance-
e     ', DDS record format: SCRN2). The Status field is on row 14 with a '?' hint and the
status description shown in pink. If the Inactive save is blocked, an error message appears
on row 21.

---

## Epic 4: Reporting

This epic covers how staff produce printed listings of LMS Course Unit records.

---

### US-006 | Print the LMS Course Unit Listing

**As a** School Administrator or Manager,
**I want to** produce a printed listing of the LMS Course Unit records,
**so that** management can review the mapping library on paper and verify it is correct and
up to date.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd05 (Print File) on the entry screen: the system submits a batch job to
  print the LMS Course Unit listing (report program SGM734).
- Given the job is submitted: I do not have to wait for it to finish. I can continue
  working immediately.
- Given the report runs: it shows the LMS Course Unit records.

**Business Rules Covered:** BR-018 (batch print submits SGM734 to background via SBMPGM)

**Note for Business Owners:** The print function depends on a shared batch job submission
utility (SBMPGM) and the report program SGM734. If these are not available in the target
environment, the print function will not work.

#### User Interface

**Screen:** LMS Course Unit ID entry (green-screen title: 'LMS Course Unit Maintenance-',
DDS record format: SCRN1). The 'Cmd 05 = Print File' action key is shown at row 22.

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Creation date not recorded | New records have a zero creation date (only creation time and created-by are set). The creation audit is incomplete. | US-003 |
| Change log image is the Course Unit snapshot | The before/after images written to the change log reflect the Course Unit master fields, not the LMS record's own fields (description, abbreviation, status). | US-004 |
| Lock prompt message mismatch | The record-lock prompt shows a message that refers to Cmd 05 / printing, which is confusing. | US-004 |
| No delete function | Records can be created and updated but never deleted; obsolete IDs must be set Inactive. | US-004 |
| Inactive guard checks books only | The guard only covers Active LMS Course Unit Book records. Other references are not checked. | US-005 |
| Spelling errors in error messages | The Inactive-guard error has "cours unit" and "exist". Cosmetic defects. | US-005 |
| User number 0 for unmapped users | Users without a Menu User Preference record get audit entries with user number 0. | US-004 |
| Minimum access level is hardcoded | The required access level is set in the controller source. Changing it requires a code change. | US-001 |
| Plain-text passwords in the user register | User passwords are stored as plain text in the School User Master. System-wide security risk. | US-001 |

---

## Considerations for Modernisation

1. **Fix the creation audit.** Populate created date (and created by/time consistently) on
   new records so the audit trail is complete from first save.

2. **Log the LMS record's own fields in the change log.** Capture the fields that actually
   change (description, course unit, abbreviation, class type, status), not only the Course
   Unit master snapshot.

3. **Fix the record-lock prompt message.** It should say the record is in use by another
   user, not refer to Cmd 05.

4. **Fix the spelling in the Inactive-guard error message.** "Active LMS cours unit book
   exist" should read "Active LMS course unit book exists".

5. **Add a guarded delete or void function.** Currently obsolete records can only be
   deactivated, and the guard checks books only. A guard covering all references would be
   cleaner.

6. **Make the access level configurable.** MINLVL=1 is currently a fixed setting in the
   controller source.

7. **Replace shared date and reference-table utilities** with built-in or consolidated
   services to remove the DATE10, DAT507, TBLF03/TBLF04, DEV500, CHG001, and SBMPGM
   dependencies.

8. **Address plain-text password storage.** This is a system-wide risk. Any modernisation
   effort must replace plain-text passwords with securely hashed credentials.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\SGM732FM.dspf*
