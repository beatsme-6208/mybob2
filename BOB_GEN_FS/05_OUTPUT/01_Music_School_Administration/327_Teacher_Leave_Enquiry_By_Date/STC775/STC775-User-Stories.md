# Teacher Leave Enquiry By Date
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Leave
Enquiry By Date module (STC775) from the perspective of the people who use it.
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
| Module | Teacher Leave Enquiry By Date |
| Primary Program | STC775 |
| Controller | STC775CL (staged) |
| Menu | Music School Administration -- Teacher Leave Administration |
| Business Area | Music School Administration |
| Primary Users | Music School Administration staff, Managers |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |

---

## Story Map Overview

The 7 user stories in this document are grouped into 3 epics. Each epic covers a
distinct business theme within the Teacher Leave Enquiry By Date module.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the module |
| Epic 2: Finding Relieved Classes | US-002, US-003, US-004, US-005 | Searching and filtering relief records |
| Epic 3: Reviewing the List | US-006, US-007 | Access-controlled review, paging, and detail |

---

## How to Access This Module

This module is accessed from the Teacher Leave Administration area of the Music School
Administration menu. The exact menu path is Unable to determine from source code.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Teacher Leave Administration | Unable to determine from source code | STC775CL -> STC775 |

---

## Epic 1: Access

This epic covers how the module is opened.

---

### US-001 | Access the Teacher Leave Enquiry By Date

**As a** Music School Administration staff user,
**I want to** open the Teacher Leave Enquiry By Date module from the menu,
**so that** I can look up which classes a teacher was relieved from.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I select the Teacher Leave Enquiry By Date menu option: the controller
  authenticates me via the standard system authentication (School area, minimum level
  1); if access is denied, nothing further is shown.
- Given the screen opens: the teacher field is blank, the applied Date From is the
  first day of the current month, the applied Date To is the last day of the current
  month, and the class, day, and leave type filters are blank.
- Given I press Cmd01 at any time: the module closes and I return to the menu.

**Business Rules Covered:** BR-001 (standard authentication at entry), BR-003 (default
search values at open), BR-004 (school user number resolution), BR-005 (module is
strictly read-only)

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (green-screen title: 'Teacher Leave Enquiry
By Date-', DDS record format: SCRN1). Full-screen form (24 rows x 80 columns) with
system name, date and time in the header.

---

## Epic 2: Finding Relieved Classes

This epic covers how staff find the relief records they need -- by teacher, class,
day, leave type, and applied date range.

---

### US-002 | Search by Teacher

**As a** Music School Administration staff user,
**I want to** enter a teacher number (or use the Search Teacher# function) and see
that teacher's relieved class records listed,
**so that** I can review the relief history for the teacher I am working on.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the teacher number blank (or enter an unknown number) and change any
  field: the error "Please enter valid teacher number." is shown and no list is
  displayed.
- Given I enter a valid teacher: the teacher's full name is displayed next to the
  field and the list shows that teacher's relieved class records.
- Given I press Cmd 02 (Search Teacher#, menu mode only): the shared teacher search
  opens; the chosen teacher is loaded into the field and the list re-queries.

**Business Rules Covered:** BR-006 (teacher number mandatory and must exist), BR-007
(Search Teacher# loads the chosen teacher), BR-012 (read stops at the To date
boundary; 'V' status skipped)

**Key Dependency:** The shared teacher search (STC501) is staged and available; its
internal behaviour is outside this module's staged source.

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (DDS record format: SCRN1). 'Teacher On
Leave.:' on row 4 with the teacher name in pink beside it; list rows from row 11 (10
visible); column headings on rows 9-10; 'Cmd 02 = Search Teacher#' at row 24 (menu
mode only).

---

### US-003 | Filter by Class Number, Applied Day, and Leave Type

**As a** Music School Administration staff user,
**I want to** restrict the list to a class number, an applied day of the week, and a
leave type,
**so that** I only see the relieved classes I need.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Class# field blank: all classes of the teacher are shown.
- Given I enter a class number: only relieved class records of that class are shown.
- Given I enter an applied day code that is not in the day code table: the error
  "Please eneter a valid day code" is shown and no list is displayed.
- Given I enter a valid day code: its description is shown next to the field and only
  rows for that day are listed; a blank day code shows all days.
- Given I leave the Leave Type field blank: all leave types are shown.
- Given I enter a leave type: only rows whose related leave application has that type
  are shown; rows without a matching application show blank leave type fields and are
  excluded when a type filter is set.

**Business Rules Covered:** BR-008 (class number filter), BR-009 (day code validated
against the day code table), BR-013 (leave type filter via the related leave
application), BR-014 ('?' prompts fill day or leave type from reference tables)

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (DDS record format: SCRN1). 'Class#...' on
row 5; 'Applied Day...' on row 6 (with the day description beside it); 'Leave Type:'
on row 7 column 51.

---

### US-004 | Use the '?' Prompts to Fill Day or Leave Type

**As a** Music School Administration staff user,
**I want to** enter '?' in the Applied Day or Leave Type field,
**so that** a value is looked up from the system reference tables and filled in for me.

**Priority:** P2 -- Nice to Have | **Confidence:** High

#### Acceptance Criteria

- Given I type '?' in the Applied Day field and press Enter: a value is retrieved from
  the day code reference table and filled into the field; if the table returns
  nothing, the previous value is kept; the filled value is then validated as normal.
- Given I type '?' in the Leave Type field and press Enter: a value is retrieved from
  the leave type reference table and filled into the field; if the table returns
  nothing, the previous value is kept; the filled value is used as the filter as
  normal.

**Business Rules Covered:** BR-014 ('?' prompts fill day or leave type from reference
tables), BR-009 (day code validated), BR-013 (leave type filter)

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (DDS record format: SCRN1). Blue '?' prompts
at row 6 column 25 (applied day) and row 7 column 66 (leave type).

---

### US-005 | Restrict by Applied Date Range

**As a** Music School Administration staff user,
**I want to** restrict the list to an applied start date range,
**so that** I only see relieved classes applied within my period of interest.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Date From or Date To blank: the matching "must be entered" error is
  shown and no list is displayed.
- Given I enter a date that is not a valid DD/MM/YYYY date: the matching "must be in
  DDMMYYYY format" error is shown.
- Given Date To is earlier than Date From: "Date To must be >= Date From." is shown
  and both date fields are highlighted.
- Given a valid range: the list starts at the first record of the teacher at or after
  Date From and stops once records fall beyond Date To.
- Given the screen opens: Date From defaults to the first day of the current month and
  Date To to the last day of the current month.

**Business Rules Covered:** BR-010 (date range mandatory, well-formed, ordered),
BR-011 (list positioned by teacher and Date From), BR-003 (default search values at
open)

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (DDS record format: SCRN1). 'Applied Date
From:' on row 7 column 3, with 'To' and the Date To field to its right.

---

## Epic 3: Reviewing the List

This epic covers the access-controlled list display, paging, and the hand-off to the
relief detail program.

---

### US-006 | Review the List with Row-Level Access Control

**As a** Music School Administration staff user,
**I want to** see relieved class rows that I am authorised to view, with unauthorised
rows displayed locked,
**so that** I see the full context but can only open details I am allowed to.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the list loads: each row is checked against my authorised school access.
- Given a row is for a school I am not authorised for: the row is displayed reversed
  and underlined, and its selection column is protected (I cannot mark it).
- Given a row is for a school I am authorised for: the row is displayed normally and
  can be marked.
- Given each row loads: the reliever teacher's name is assembled from the teacher
  master; if the reliever record is missing, the name is blank.
- Given each row loads: the applied start date and relieved date are shown in
  DD/MM/YYYY format (stored as numeric YYYYMMDD).

**Business Rules Covered:** BR-015 (row-level access check per school), BR-016
(reliever teacher name from the teacher master), BR-017 (dates stored YYYYMMDD,
displayed DD/MM/YYYY)

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (DDS record format: SCRN1/SCRN2). List rows
from row 11: school, class#, course unit, leave type, applied start date (green),
applied day (yellow), start/end times, relieved date (red), reliever teacher name.

---

### US-007 | Page and View Relief Detail

**As a** Music School Administration staff user,
**I want to** page through the list and open the relief detail for a marked row,
**so that** I can inspect the complete relieved class record.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given more than 10 relieved class records match my search: the first 10 rows are
  shown; once the matching records run past one page the Roll-Up key becomes
  available.
- Given I press Roll-Up: the next page of rows loads.
- Given I mark a row with I and press Enter: the relieved class detail program opens
  for that record, receiving the school user number, the leave application number, and
  the class sequence number.
- Given I return from the detail: the I mark on the row is cleared and I remain on the
  list.
- Given I type any other character in the selection column: it is silently cleared
  with no message.
- Given no relieved class records match my search: no list rows are shown and no row
  can be selected.

**Business Rules Covered:** BR-018 (subfile pages of 10 rows), BR-019 ('I' selection
opens the relief detail program)

**Key Dependency:** The detail program STC732 is Not found (source not staged); its
behaviour is outside this module's staged source.

#### User Interface

**Screen:** Teacher Leave Enquiry By Date (DDS record format: SCRN1/SCRN3). 'Cmd 01 =
Return' at row 23; 'I - Views Detail' in blue at row 23 column 28; 'Cmd 02 = Search
Teacher#' at row 24 (menu mode only).

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| To-date default not fully traceable | The default To date depends on a utility whose staged source is a placeholder; the derivation (next month minus one day) is traceable, the exact value is Unable to determine from source code. | US-001, US-005 |
| Menu path not visible | The exact menu option number is not in the staged source. | US-001 |
| Class last applied vs relieved date | The list window boundary is the class last applied date, while the row displays the relieved date; the two differ. | US-005, US-006 |
| Missing application shows blank row fields | Rows without a matching leave application record are listed with blank leave type and application fields. | US-003 |
| Detail program not staged | STC732 was not staged; its screens and rules cannot be documented here. | US-007 |
| Forward paging only | The list pages forward only; going back requires re-searching. | US-007 |
| Unauthorised rows still visible | Locked rows still display the data; only the action is blocked. | US-006 |
| Shared utility dependencies | Date handling, validation, name assembly, access checks, and reference lookups depend on shared utility programs. | US-002, US-003, US-004, US-005, US-006 |

---

## Considerations for Modernisation

1. **Make the default date window explicit** (e.g. "current month") using native date
   arithmetic instead of the date utility chain.
2. **Hide or summarise unauthorised rows** rather than displaying them locked.
3. **Decide the treatment of rows without a matching leave application.**
4. **Add backward paging** (roll-down with wrap) to the list.
5. **Replace shared utilities with built-ins** for date handling, name assembly,
   access checks, and reference-table access.
6. **Stage STCRELLA, STCAPL, and STC732** so the key structure and the detail screen
   can be fully specified.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\STC775_Teacher_Leave_Enquiry_By_Date\STC775FM.DSPF*
