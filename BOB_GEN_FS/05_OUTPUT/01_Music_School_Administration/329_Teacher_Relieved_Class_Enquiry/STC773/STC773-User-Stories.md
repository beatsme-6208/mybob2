# Teacher Relieved Class Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Relieved Class
Enquiry module (STC773CL/STC773) from the perspective of the people who use it. Stories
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
| Module | Teacher Relieved Class Enquiry |
| Primary Program | STC773 |
| Controller | STC773CL |
| Menu | Music School Administration (option number Unable to determine from source code) |
| Access Level | School User, minimum level 1 (hardcoded in STC773CL) |
| Business Area | Music School Administration -- Teacher Leave Administration |
| Primary Users | School administration users, education department users |
| Source Files | STC773CL (CLP, 28 lines), STC773 (RPG, 457 lines), STC773FM (DSPF) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 5 user stories in this document are grouped into 3 epics. Each epic covers a distinct
business theme within the Teacher Relieved Class Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Searching Relief Records | US-002, US-003 | Locating the right teacher's relieved classes with filters |
| Epic 3: Browsing and Drilling Down | US-004, US-005 | Reviewing the list, recognising access limits, opening detail |

---

## How to Access This Module

This module is accessed from the Music School Administration menu. The exact menu option
number is Unable to determine from source code. Access is subject to the School User
security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number Unable to determine from source code) | STC773CL |

---

## Epic 1: Access and Security

This epic covers who is allowed to use the Teacher Relieved Class Enquiry module and what
happens when access is verified before the screen appears.

---

### US-001 | Secure Access to Teacher Relieved Class Enquiry

**As a** school administration user,
**I want to** be sure that only authorised school staff can open the Teacher Relieved
Class Enquiry module,
**so that** teacher relief data is protected from unauthorised viewing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the Teacher Relieved Class Enquiry module, when the system
  checks the user against the registered School Users, then only users with a School User
  account and access level 1 or higher are allowed in. Everyone else is turned away
  before any screen is shown.
- Given an authorised user passes the access check, then the search screen (SCRN1) opens
  with the default relieved date range pre-filled.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.

**Business Rules Covered:** BR-001 (access check required), BR-002 (minimum access level
1 applies)

**Key Dependency:** Requires the School User register to be maintained with up-to-date
user accounts and access levels.

#### User Interface

No screen is presented during the access check. The check runs silently in the controller
before any screen is displayed. If the user passes, the enquiry screen opens immediately.
If the user does not pass, the system returns quietly to the calling menu. (green-screen
title: 'Teacher Relieved Class Enquiry', DDS record format: SCRN1)

---

## Epic 2: Searching Relief Records

This epic covers how the user finds the right teacher's relieved classes and narrows the
result with course unit, day, and date range filters.

---

### US-002 | Look Up a Teacher's Relieved Classes by Date Range

**As a** school administration user,
**I want to** enter a teacher number and a relieved date range and see every class that
teacher was relieved from within that range,
**so that** I can review the teacher's relief history for the period I am interested in.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module: the Relieved Date From is pre-filled with the day after
  today, and Relieved Date To is pre-filled with a date derived by the system (see
  Known Gaps); both dates can be edited.
- Given I type a teacher number that does not exist and press Enter: the message
  "Please enter valid teacher number." is shown and no list is produced.
- Given I leave Date From or Date To blank and press Enter: the corresponding
  "Date From/To must be entered." message is shown.
- Given I enter an invalid date (for example 31/02/2026): "Date From/To must be in
  DDMMYYYY format." is shown.
- Given I enter a Date To earlier than Date From: "Date To must be >= Date From." is
  shown.
- Given all search fields are valid: the list shows one row per class relief for that
  teacher with a relieved date from Date From through Date To, in file order.

**Business Rules Covered:** BR-003 (teacher number valid), BR-006 (Date From mandatory),
BR-007 (Date To mandatory and not before From), BR-008 (dates well-formed), BR-009
(forward positioning on teacher + From)

#### User Interface

**Screen:** Teacher Relieved Class Enquiry (green-screen title: 'Teacher Relieved Class
Enquiry', DDS record format: SCRN1). Row 4: Relief Teacher number (editable, or protected
in called-by-program mode) with the resolved teacher name beside it. Row 7: Relieved Date
From and To (DDMMYYYY display). Rows 9-10: list column headers (Sel, school, class
number, course unit, leave type, reliever number, last appointment date, relieved date,
day, class start/end time, number of students). Row 21: error message line. Row 22:
screen title line. Row 23: 'Cmd 01 = Return', 'Cmd 03 = Course Unit', and the hint
"'I' - Views Detail" (blue). Row 24 (menu mode only, hidden in called-by-program mode):
'Cmd 02 = Search Teacher#'. The Roll-Up key loads the next page.

---

### US-003 | Refine the Search by Course Unit and Teaching Day

**As a** school administration user,
**I want to** restrict the list to a specific course unit (which I can look up by short
name) and/or a specific teaching day,
**so that** I only see the relief records relevant to the course or day I am working on.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd03: a course unit search popup opens; when I select a unit, its short
  name, number and description are filled in and the list regenerates.
- Given I type a course unit short name that does not exist and press Enter: the message
  "Please eneter a valid course unit" (verbatim) is shown.
- Given I enter a valid course unit: only rows for that course unit are listed.
- Given I leave the course unit blank: all course units are listed.
- Given I enter a day code that is not in the day reference table and press Enter: the
  message "Please eneter a valid day code" (verbatim) is shown.
- Given I type a question mark in the day field: the system loads the last day code value
  into the field.
- Given I enter a valid day: only rows for that teaching day are listed.
- Given I leave the day blank: all days are listed.

**Business Rules Covered:** BR-004 (course unit filter valid), BR-005 (day filter valid,
question-mark loads last value)

#### User Interface

**Screen:** Teacher Relieved Class Enquiry (DDS record format: SCRN1). Row 5: Course
Unit short name (8 characters) with the resolved unit description beside it. Row 6:
Relieved Day (1 character) with the resolved day description beside it, and a '?' hint in
blue next to the day field.

---

## Epic 3: Browsing and Drilling Down

This epic covers reviewing the produced list, recognising which rows the user has access
to, and opening the leave application detail behind a row.

---

### US-004 | Browse the List and Open the Leave Application Detail

**As a** school administration user,
**I want to** page through the list of relieved classes and open the leave application
behind any listed row,
**so that** I can understand why a relief happened and how it was approved.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the list is displayed: each row shows the school, class number, course unit, the
  leave type that caused the relief (blank when no matching leave application exists),
  the reliever (substitute) teacher number, the last appointment date, the relieved date
  and day, the class start and end times, and the number of students.
- Given I type the letter I in the selection column of a row and press Enter: the leave
  application detail screen for that row opens (program STC732).
- Given I return from the detail screen: my I mark is cleared and the list is
  redisplayed.
- Given I type any other letter in the selection column and press Enter: the letter is
  silently cleared and the list is redisplayed; no detail opens.
- Given I press Roll-Up: the next page of records (10 rows per page) is loaded.
- Given I want earlier rows: there is no Roll-Down key; I must re-enter the search or
  narrow the date range.
- Relief records whose class status is 'V' never appear in the list (the meaning of
  status 'V' is Unable to determine from source code).

**Business Rules Covered:** BR-009 (result set), BR-010 (status 'V' excluded), BR-012
(I opens detail), BR-013 (leave type resolved from leave application), BR-015 (forward
paging only), BR-014 (read-only)

#### User Interface

**Screen:** list rows on SCRN2 (DDS record format: SCRN2), 10 per page under SCRN1
(SFLSIZ 11, SFLPAG 10, overlay). The selection column (row 11, column 2) accepts I. The
hint "'I' - Views Detail" is shown in blue on SCRN3 (row 23).

---

### US-005 | Recognise Which Listed Schools I Am Not Authorised for

**As a** school administration user,
**I want to** see at a glance which listed classes belong to schools I do not have access
to,
**so that** I am aware of the access boundary even though the rows are still listed.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given the list is displayed: for each row, the system checks my access to the school of
  that class using my school user number.
- Given a row's school is not accessible to me: the row's selection column is marked with
  the value 1 and the row is displayed in protected blue; the row remains visible in the
  list.
- Given a row's school is accessible to me: the selection column is an empty, underlined
  input field where I can type I.
- Note for business owners: the module does not physically block marking an unauthorised
  row with I; whether the detail program then allows the view is Unable to determine from
  source code (STC732 is not staged).

**Business Rules Covered:** BR-011 (per-row access check and flag), BR-017 (school user
number resolved from the User Preference register)

#### User Interface

**Screen:** list rows on SCRN2. Authorised rows: selection column underlined (input).
Unauthorised rows: selection column shows 1 in blue and is protected (not editable in the
normal colour scheme).

---

## Known Gaps and Business Risks

The following gaps exist in the current system. Business owners should be aware of these
when planning any modernisation or migration work.

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Detail program STC732 not in staged source | The screen and rules of the leave application detail (opened with I) cannot be documented from staged source. | US-004 |
| Primary file STCRELL9 not staged | The relief file's exact structure, key, and status code meanings are inferred from usage. Status 'V' meaning unknown. | US-002, US-004 |
| No Roll-Down key | The list cannot be paged backward; earlier rows require re-searching. | US-004 |
| Unauthorised rows remain selectable | Rows for inaccessible schools are listed and can be marked I; downstream enforcement is unknown. | US-005 |
| Default Date To derivation opaque | The default Date To comes from a chain of shared date utilities whose business intent is not documented in source. | US-002 |
| Default Date From has no month rollover | On months with 31 days the default Date From can be day 32, an invalid date the user must correct. | US-002 |
| Minimum access level hardcoded | Changing the required access level requires a code change and recompile. | US-001 |
| Spelling errors in messages | "eneter" appears in three error messages. | US-003 |

---

## Considerations for Modernisation

1. **Add backward paging or a scrollable grid** so users can revisit earlier rows without
   re-searching.
2. **Make the access boundary explicit:** hide, grey out, or hard-block unauthorised rows
   and enforce the check in the detail program as well.
3. **Surface the class status** (including the excluded 'V' status) in the list or in a
   filter, with its business meaning documented.
4. **Replace the opaque default date derivation** with a documented, simple rule and
   fix the 31-day month rollover in the Date From default.
5. **Make the access level configurable** instead of hardcoded in the controller.
6. **Fix the "eneter" typos** in the error messages.
7. **Replace shared date and reference-table utilities** with native date handling and a
   maintained reference-data service.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC773_Teacher_Relieved_Class_Enquiry\STC773FM.DSPF*
