# Teacher Leave Application Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Leave
Application Enquiry module (STC730) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story
to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Leave Application Enquiry |
| Primary Program | STC730 |
| Controller | STC730CL (staged) |
| Menu | Music School Administration -- Teacher Leave Administration |
| Business Area | Music School Administration |
| Primary Users | Music School Administration staff, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Teacher Leave Application Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module |
| Epic 2: Finding Leave Applications | US-002, US-003, US-004, US-005 | Scoping by teacher, filtering, and reviewing |
| Epic 3: Viewing Application Detail | US-006, US-007 | Paging and the detail hand-off |

---

## How to Access This Module

This module is accessed from the Teacher Leave Administration area of the Music School
Administration menu. The exact menu path is Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave Administration | Unable to determine from source code | STC730CL -> STC730 |

---

## Epic 1: Access

This epic covers how the module is opened.

---

### US-001 | Access the Teacher Leave Application Enquiry

**As a** Music School Administration staff user,
**I want to** open the Teacher Leave Application Enquiry module from the menu,
**so that** I can look up leave applications raised by teachers.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the Teacher Leave Application Enquiry menu option: the controller
  authenticates me via the standard system authentication (School area, minimum level
  1) and resolves my school user number; if access is denied, nothing further is
  shown.
- Given the screen opens: the teacher number field is blank and editable, the status
  is blank (captioned "(Blank for all)"), the start date is blank, and the leave type
  is blank with a '?' prompt.
- Given the module is opened from another program with a teacher number: the teacher
  field is locked and pre-scoped, and the name, quit date, and balances are shown
  pre-loaded.
- Given I press Cmd01 at any time: the module closes and I return to the menu.

**Business Rules Covered:** BR-001 (standard authentication at entry), BR-002 (two
entry modes)

#### User Interface

**Screen:** Teacher Leave Application Enquiry (green-screen title: 'Teacher Leave
Application Enqui-ry', DDS record format: SCRN1). Full-screen form (24 rows x 80
columns) with system name, date and time in the header.

---

## Epic 2: Finding Leave Applications

This epic covers how staff scope the enquiry to a teacher, apply filters, and review
the resulting list.

---

### US-002 | Select the Teacher

**As a** Music School Administration staff user,
**I want to** enter a teacher number and see the teacher's name, quit date, and
current leave balances,
**so that** I know which teacher I am looking at and what entitlement they hold.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the teacher number blank and change any field: the error "Teacher#
  must not be BLANK." is shown and no list is displayed.
- Given I enter a teacher number that does not exist: the error "Teacher# does not
  exist, please check." is shown.
- Given I enter a valid teacher: the full name is displayed next to the field, the
  quit date is shown (or blank when the teacher has no quit date), and the HL and MC
  balance hours are shown under "Bal HL/MC AsAtNow".
- Given the balances are calculated: only entitlement records whose validity period
  includes the current year-month are summed, separately for HL and MC.

**Business Rules Covered:** BR-004 (teacher mandatory and must exist), BR-003 (current
leave balance), BR-005 (quit date displayed), BR-006 (module is strictly read-only)

**Key Dependency:** Balance data comes from the leave entitlement file; its definition
is not staged, so the validity-period fields are derived from usage.

#### User Interface

**Screen:** Teacher Leave Application Enquiry (DDS record format: SCRN1). 'Teacher#...'
on row 3 with the name in yellow beside it and the quit date (red) on the right;
'Bal HL/MC AsAtNow:' on row 5 with two hour values.

---
### US-003 | Filter by Application Status, Start Date, and Leave Type

**As a** Music School Administration staff user,
**I want to** restrict the list to an application status, an application start date,
and/or a leave type,
**so that** I only see the applications I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Leave Status field blank: all statuses are included (caption
  "(Blank for all)").
- Given I enter a status: only applications with that status are shown; the status
  character is not validated against a list of allowed values (that validation is
  disabled in the source), so an unknown value is accepted and simply returns an
  empty list.
- Given I type '?' in the Leave Status field: a value is retrieved from the status
  reference table ('SAPSTS') and filled in; a blank result clears the field, which
  then behaves as blank (all).
- Given I leave StartDate From blank: no date filtering is applied.
- Given I enter a start date that is not a valid DD/MM/YYYY date: "Invalid date input,
  try again !" is shown and no list is displayed.
- Given I enter a valid start date: applications started before it are not shown;
  applications started on or after it are shown (there is no To-date boundary).
- Given I leave the Leave Type field blank: all leave types are included (caption
  "(Blank for all)" after the search).
- Given I enter a leave type: only applications of that type are shown.

**Business Rules Covered:** BR-007 (status filter with blank-for-all default), BR-008
(start date From optional and one-sided), BR-009 (leave type filter), BR-010 ('?'
prompt fills the status)

#### User Interface

**Screen:** Teacher Leave Application Enquiry (DDS record format: SCRN1). 'Leave
Status.:' on row 4 (with a '?' prompt); 'StartDateFrom:' on row 5 with the
'(DDMMYYYY)' hint; 'Leave Type...:' on row 6 (with a '?' prompt).

---

### US-004 | Show the Leave Type Description

**As a** Music School Administration staff user,
**I want to** enter a leave type (or use the '?' prompt) and see its description,
**so that** I can confirm the leave type I am interested in.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a leave type that exists in the leave type register: its description
  is shown in pink next to the field.
- Given I enter a leave type that does not exist: no description is shown (no error);
  the list is still filtered to that type, so the result is empty.
- Given I type '?' in the Leave Type field and press Enter: a value is retrieved from
  the leave type reference table ('SAPLVT') and filled into the field; a blank result
  clears the field.
- Note: in addition to showing the description, the entered leave type restricts the
  list to applications of that type only (blank = all).

**Business Rules Covered:** BR-009 (leave type filters the list and shows its
description)

#### User Interface

**Screen:** Teacher Leave Application Enquiry (DDS record format: SCRN1). 'Leave
Type...:' on row 6 with a blue '?' prompt and the description in pink beside it.

---

### US-005 | Review the Application List

**As a** Music School Administration staff user,
**I want to** see the teacher's leave application records listed,
**so that** I can review their leave history.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid teacher: the list shows that teacher's applications positioned in the
  application file; only that teacher's records are considered.
- Given each list row: it shows the application number (blue), leave type (yellow),
  start date (green), end date, start time (red), hours with 2 decimal places (pink),
  a day/hour label ('Hour', 'Day ', or blank depending on the record), the reason, and
  the application status (pink).
- Given dates on the list: they are displayed in DD/MM/YYYY format (stored as numeric
  YYYYMMDD).
- Given a status filter is set: records with a different status are skipped during
  the page read.
- Given a leave type filter is set: records with a different leave type are skipped
  during the page read (blank = all).
- Given a StartDate From is set: records started before that date are skipped during
  the page read.

**Business Rules Covered:** BR-011 (list positioned by teacher number), BR-008 (start
date From one-sided filter), BR-009 (leave type filter)

#### User Interface

**Screen:** Teacher Leave Application Enquiry (DDS record format: SCRN1/SCRN2). Column
headings on row 8; list rows from row 9 (13 visible).

---

## Epic 3: Viewing Application Detail

This epic covers paging the list and the hand-off to the application detail program.

---

### US-006 | Page Through the Application List

**As a** Music School Administration staff user,
**I want to** page forward through the application list,
**so that** I can review all of a teacher's applications even when there are more
than 13.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given more than 13 applications match my search: the first 13 rows are shown; once
  the matching records run past one page the Roll-Up key becomes available.
- Given I press Roll-Up: the next page of rows loads.
- Given no applications match my search: no list rows are shown and no row can be
  selected.

**Business Rules Covered:** BR-012 (subfile pages of 13 rows)

#### User Interface

**Screen:** Teacher Leave Application Enquiry (DDS record format: SCRN1/SCRN3). 'Roll
Keys to Page' shown in green at row 24.

---

### US-007 | View Application Detail

**As a** Music School Administration staff user,
**I want to** mark an application row with I and have the full application detail
opened,
**so that** I can inspect the complete application.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row with I and press Enter: the application detail program (STC731)
  opens for that application, receiving the school user number (resolved by the
  authentication in the controller) and the application number.
- Given I return from the detail: the I mark on the row is cleared and I remain on the
  list.
- Given I type any other character in the selection column: the message "Please select
  by 'I' the record !" is shown; the invalid mark is not auto-cleared and remains on
  the row until I correct it.

**Business Rules Covered:** BR-013 ('I' selection opens the application detail
program)

**Key Dependency:** The detail program STC731 is Not found (source not staged); its
screens and rules cannot be documented here.

#### User Interface

**Screen:** Teacher Leave Application Enquiry (DDS record format: SCRN1/SCRN3). 'I =
View Detail' shown in red at row 24; 'Cmd 01 = Return' at row 24 column 2.

---
## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Status validation disabled | Bad status characters are accepted (the list simply shows nothing for them); the intended validation is disabled in the source. | US-003 |
| One-sided date filter | Only a From date exists; long histories are not bounded by a To date. | US-003 |
| Invalid selection marks persist | An invalid selection mark is not cleared automatically; the user must correct it before the selection is honoured. | US-007 |
| Key structures not staged | STCAPLL2 and STCETLL2 definitions were not staged; positioning and balance-window behaviour rely on key order that could not be confirmed. | US-002, US-005 |
| Detail program not staged | STC731 was not staged. | US-007 |
| Forward paging only | The list pages forward only; going back requires re-searching. | US-006 |
| Shared utility dependencies | Date handling, validation, name assembly, and reference lookups depend on shared utility programs. | US-002, US-003, US-005 |

---

## Considerations for Modernisation

1. **Re-enable status value validation** so users get feedback on invalid status
   codes.
2. **Add a To date or month picker** to bound long application histories.
3. **Auto-clear invalid selection marks** (or reject entry with a field highlight).
4. **Add backward paging** (roll-down with wrap) to the list.
5. **Replace the '?' convention** with pick lists for status and leave type.
6. **Replace shared utilities with built-ins** for date handling and reference-table
   access.
7. **Stage STCAPLL2, STCETLL2, and STC731** so the key structures and the detail
   screen can be fully specified.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC730_Teacher_Leave_Application_Enquiry\STC730FM.DSPF*
