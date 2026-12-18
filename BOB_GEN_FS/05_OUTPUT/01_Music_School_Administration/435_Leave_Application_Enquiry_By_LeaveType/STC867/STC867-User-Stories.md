# Leave Application Enquiry By LeaveType
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Leave Application
Enquiry By Leave Type module (STC867) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

No controller (CL) program was staged for this module; the stories below are based on
the staged RPG program and display file.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | S435 -- Leave Application Enquiry By LeaveType |
| Primary Program | STC867 |
| Controller | Not staged (no CL program supplied) |
| Menu | Music School Administration -- Teacher Leave Administration |
| Business Area | Music School Administration |
| Primary Users | Music School Administration staff, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Leave Application Enquiry module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module |
| Epic 2: Finding Leave Applications | US-002, US-003, US-004, US-005 | Searching, filtering, and paging applications |
| Epic 3: Viewing Application Detail | US-006 | Opening the delegated detail screen |

---

## How to Access This Module

This module is accessed from the Teacher Leave Administration area of the Music School
Administration menu. The exact menu path is Unable to determine from source code (no
controller staged).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave Administration | Unable to determine from source code | STC867 |

---

## Epic 1: Access

This epic covers how the module is opened.

---

### US-001 | Access the Leave Application Enquiry

**As a** Music School Administration staff user,
**I want to** open the Leave Application Enquiry By Leave Type module from the menu,
**so that** I can look up leave applications raised by teachers.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the Leave Application Enquiry By LeaveType menu option: the enquiry
  screen opens with the default leave type pre-filled, the status blank (captioned
  "(Blank for all)"), and From/To dates defaulted from the system date.
- Given the screen opens: the leave description for the default leave type is shown next
  to the leave type field.
- Given I press Cmd01 at any time: the module closes and I return to the menu.

**Business Rules Covered:** BR-001 (no controller supplied; no authentication in the
program), BR-002 (default search values at open)

**Important Note for Business Owners:** No controller program was staged and the program
itself performs no access check; whether an access gate exists at the menu level is
Unable to determine from source code.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (green-screen title: 'Leave
Application Enquiry By Leave- Type', DDS record format: SCRN1). Full-screen form (24
rows x 80 columns) with system name, date and time in the header.

---

## Epic 2: Finding Leave Applications

This epic covers how staff find the applications they need -- by leave type, status, and
start date range.

---

### US-002 | Search Leave Applications by Leave Type

**As a** Music School Administration staff user,
**I want to** enter a leave type and see all applications of that type listed,
**so that** I can review the applications for the leave type I am working on.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the leave type blank and change any field: the error "Leave type must be
  entered." is shown and no list is displayed.
- Given I enter a leave type that does not exist: the error "Leave type is not valid."
  is shown and no list is displayed.
- Given I enter a valid leave type: the list shows applications of that type with
  application number, teacher number, teacher full name, leave type, hours, day/hour
  flag, start date, end date, start time, and status.
- Given a valid leave type: its description is displayed next to the field.

**Business Rules Covered:** BR-004 (leave type mandatory and must exist), BR-007 (list
positioned by leave type), BR-008 (teacher name assembly)

**Key Dependency:** Teacher names come from the teacher master; the detail screen is
opened by a separate program (STC731) not staged in the source set.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'Leave
Type...' on row 3 with the description in yellow beside it; list rows from row 9 (13
visible); column headings on row 8.

---

### US-003 | Filter by Application Status and Start Date Range

**As a** Music School Administration staff user,
**I want to** restrict the list to a specific application status and to an application
start date range,
**so that** I only see the applications I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the status blank: all statuses are included (caption "(Blank for all)").
- Given I enter a status: only applications with that status are shown; the program does
  not validate the status character against a list of allowed values (that validation is
  disabled in the source).
- Given I leave Date From or Date To blank: the matching "must be entered" error is
  shown.
- Given I enter a date that is not a valid DD/MM/YYYY date: the matching "must be in
  DDMMYYYY format" error is shown.
- Given Date To is earlier than Date From: "Date To must be >= Date From." is shown and
  both date fields are highlighted.
- Given a valid range: only applications whose start date falls within From..To are
  shown.

**Business Rules Covered:** BR-006 (date range mandatory, well-formed, ordered),
BR-014 (status filter), BR-015 (date range applied during read)

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'Leave
Status.:' on row 4; 'Application Start Date :' with From and To fields on row 6.

---

### US-004 | Use the '?' Prompts to Fill Leave Type or Status

**As a** Music School Administration staff user,
**I want to** enter '?' in the Leave Type or Leave Status field,
**so that** a value is looked up from the system reference tables and filled in for me.

**Priority:** P2 -- Nice to Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I type '?' in the Leave Type field and press Enter: a value is retrieved from
  the reference table and filled into the field, then the leave type is validated as
  normal.
- Given I type '?' in the Leave Status field and press Enter: a value is retrieved from
  the reference table and filled into the field.

**Business Rules Covered:** BR-005 ('?' prompt fills values from reference tables)

**Needs Business Clarification:** The table-name assignment for the lookup exists only
in disabled code; the exact reference table consulted is Unable to determine from source
code.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). Blue '?'
prompts at row 3 column 20 (leave type) and row 4 column 20 (status).

---

### US-005 | Page Through the Application List

**As a** Music School Administration staff user,
**I want to** page forward through the application list,
**so that** I can review all matching applications even when there are more than 13.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given more than 13 applications match my search: the first 13 rows are shown.
- Given I press the Roll-Up key: the next page of 13 rows loads.
- Given no applications match my search: no list rows are shown and no row can be
  selected.

**Business Rules Covered:** BR-010 (subfile pages of 13 rows)

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'Roll
Keys to Page' shown in green at row 24.

---

## Epic 3: Viewing Application Detail

This epic covers the hand-off from the list to the application detail program.

---

### US-006 | View Application Detail

**As a** Music School Administration staff user,
**I want to** mark an application row with I and have the full application detail
opened,
**so that** I can inspect the complete application.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I mark a row with I and press Enter: the application detail program opens for
  that application; the module passes the school user number and the application number.
- Given I return from the detail: the I mark on the row is cleared and I remain on the
  list.
- Given I type any other character in the selection column: it is silently cleared with
  no message.
- Given my system user has no preference record: the school user number passed is zero.

**Business Rules Covered:** BR-011 ('I' selection opens STC731), BR-012 (other codes
cleared), BR-003 (school user number resolution)

**Key Dependency:** The detail program STC731 is Not found (source not staged); its
behaviour is outside this module's staged source.

#### User Interface

**Screen:** Leave Application Enquiry By LeaveType (DDS record format: SCRN1). 'I = View
Detail' shown in red at row 24; 'Cmd 01 = Return' at row 24 column 2.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No controller staged | The CL controller (if any) was not supplied; the menu path and access gate cannot be confirmed from the staged source. | US-001 |
| Authentication not visible | No authentication call exists in the staged source. | US-001 |
| To-date default not fully traceable | The default To date depends on a utility whose staged source is a placeholder; the exact default is Unable to determine from source code. | US-001 |
| '?' lookup table unknown | The reference table behind the '?' prompts is set only in disabled code. | US-004 |
| No status value validation | Bad status characters are accepted (the list simply shows nothing for them); the intended validation is disabled. | US-003 |
| Detail program not staged | STC731 was not staged; its screens and rules cannot be documented here. | US-006 |
| Forward paging only | The list pages forward only; going back requires re-searching. | US-005 |
| Shared utility dependencies | Date handling, validation, name assembly, and reference lookups depend on shared utility programs. | US-002, US-003 |

---

## Considerations for Modernisation

1. **Confirm and document the entry path and access control** and align with the
   standard authentication pattern used by the rest of the system.
2. **Make the default date window explicit** (e.g. "next month") using native date
   arithmetic instead of the DAT512/DATE06 sequence.
3. **Fix or remove the '?' prompt wiring** so the intended reference tables are used
   consistently.
4. **Re-enable or remove the status value validation** so users get feedback on invalid
   status codes.
5. **Add backward paging** (roll-down with wrap) to the list.
6. **Replace shared utilities with built-ins** for date handling and reference-table
   access.
7. **Stage STCAPLL3 and STC731** so the application file's key structure and the detail
   screen can be fully specified.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC867_Leave_Application_Enquiry_By_LeaveType\STC867FM.DSPF*
