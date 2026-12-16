# User Stories: Course Unit Extension Enquiry

**Module:** SGM638 - Course Unit Extension Enquiry
**Menu Description:** Course Unit Extension Enquiry
**Business Domain:** Music School Administration - Course Catalogue
**Document Standard:** Business View v2
**Last Updated:** December 2026 (Session 28)

---

## Epic Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the screen and understanding its mode |
| Epic 2: Finding and Browsing Records | US-002, US-003, US-004 | Locating extension records by unit and paging |
| Epic 3: Selecting an Extension (Maintenance Mode) | US-005 | Returning a selection to a calling programme |
| Epic 4: Exit and Navigation | US-006 | Leaving the screen safely |

---

## How to Access This Module

This screen is available as option 31 on the School Course Administration menu. It is also called automatically by the Course Unit Extension Maintenance programme (SGM637) when the user searches for an existing extension record using Cmd 02.

| Menu | Option | Called Program |
|---|---|---|
| School Course Administration | 31 | SGM638CL |
| Course Unit Extension Maintenance (internal) | Cmd 02 | SGM638 |

---

## Epic 1: Access and Security

---

### US-001: Open the Course Unit Extension Enquiry Screen

**As a** school administrator,
**I want to** open the Course Unit Extension Enquiry screen from the menu,
**So that** I can browse the booking codes and month schedules assigned to course units.

**Priority:** P0 | **Confidence:** High

#### Acceptance Criteria

- **Given** I select option 31 from the School Course Administration menu,
  **Then** the Course Unit Extension Enquiry screen (green-screen title: 'Search For Course Unit Extension') opens in read-only Enquiry mode.

- **Given** the screen is in Enquiry mode,
  **Then** no selection field input is possible, and the command bar does not show "Select with an X".

#### Business Rules Covered
BR-001

#### Notes for Business Owners
When called from option 31, no access level check is performed. Any user with IBM i authority to the menu item can open this screen. If the booking code data is commercially sensitive, the system owner should review whether SGM580 authentication should be added.

#### User Interface
Screen: Course Unit Extension Enquiry (green-screen title: 'Search For Course Unit Extension'), mode: Enquiry (read-only)
Fields visible: Date, company name, Course Unit Code search field, unit description, results list
Action keys: Cmd 01 = End, Roll Up = next page

---

## Epic 2: Finding and Browsing Records

---

### US-002: Search by Course Unit Code

**As a** school administrator,
**I want to** type a Course Unit Code in the search field to jump to that unit's extension records,
**So that** I do not have to scroll through all units to find the one I need.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** I type a Course Unit Code in the "Start at Course Unit" field and press Enter,
  **Then** the results list repositions to begin at the first extension record for that unit code or the nearest code after it.

- **Given** a Course Unit Code is passed in by the calling programme,
  **Then** the code is pre-filled in the search field and the matching unit description is shown in the header.

#### Business Rules Covered
BR-002, BR-003

#### User Interface
Screen: Course Unit Extension Enquiry (green-screen title: 'Search For Course Unit Extension'), mode: Enquiry
Search field: Course Unit Code (8-character, underlined, turquoise)
Unit description display (read-only, pink, 40 characters)

---

### US-003: Understand Booking Code Descriptions in the List

**As a** school administrator,
**I want to** see the full description of each Booking Code alongside the code,
**So that** I do not need to memorise what each three-character code means.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** an extension record has a Booking Code,
  **When** the row is loaded into the results list,
  **Then** the Booking Code and its full description are both displayed on the same row.

- **Given** no description is found in the shared code table for a Booking Code,
  **Then** the description column is blank for that row, but the code is still displayed.

#### Business Rules Covered
BR-004

#### Notes for Business Owners
If a Booking Code appears without a description, this indicates the code exists in the extension table but has not been registered in the shared code table. This should be investigated and the table updated.

#### User Interface
Screen: Course Unit Extension Enquiry (green-screen title: 'Search For Course Unit Extension'), mode: Enquiry
Results list columns: Unit Code, Unit Description, Month, Booking Code (blue), Booking Code Description (pink), Enrolment Report Flag (yellow)

---

### US-004: View Enrolment Report Flag per Row

**As a** school administrator,
**I want to** see the Enrolment Report flag for each extension row,
**So that** I can confirm which bookings are included in enrolment reporting.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** I look at the results list,
  **Then** each row shows the Enrolment Report flag character in the rightmost column.

#### Business Rules Covered
BR-005

#### User Interface
Screen: Course Unit Extension Enquiry (green-screen title: 'Search For Course Unit Extension'), mode: Enquiry
Enrolment Report Flag column: single character, yellow, far-right column of each row

---

### US-004b: Page Through Results

**As a** school administrator,
**I want to** scroll through extension records when there are more than 14 rows,
**So that** I can see all extensions for all units.

**Priority:** P1 | **Confidence:** High

#### Acceptance Criteria

- **Given** there are more extension records than fit on one page (14 rows),
  **When** I press the Roll Up key,
  **Then** the next page of records is loaded.

- **Given** I am on the last page,
  **When** I press Roll Up,
  **Then** no additional records are shown.

#### Business Rules Covered
BR-009

---

## Epic 3: Selecting an Extension Record (Maintenance Mode)

---

### US-005: Select an Extension Record to Return to Caller

**As a** user of Course Unit Extension Maintenance,
**I want to** select an extension record from the search screen,
**So that** the maintenance programme receives the correct Course Unit Short Name to work with.

**Priority:** P0 | **Confidence:** High

#### Acceptance Criteria

- **Given** this screen is opened from SGM637 (Course Unit Extension Maintenance) in Maintenance mode,
  **Then** the selection field is active and the command bar shows "Select with an X".

- **Given** I type X in the selection field for one row and press Enter,
  **Then** the Course Unit Short Name for that row is returned to the calling programme, and this screen closes.

- **Given** I type any character other than X in the selection field,
  **Then** the entry is cleared and the screen refreshes without returning a value.

#### Business Rules Covered
BR-006, BR-007

#### Notes for Business Owners
Only one row can be selected per session. Once a selection is confirmed, the screen closes immediately.

#### User Interface
Screen: Course Unit Extension Enquiry (green-screen title: 'Search For Course Unit Extension'), mode: Maintenance
Selection field: 1-character input, underlined, pink (active in Maintenance mode only)
Command bar (Maintenance mode): Cmd 01 = End, Select with an X, Roll Keys to Page

---

## Epic 4: Exit and Navigation

---

### US-006: Exit Without Selecting

**As a** user of the Course Unit Extension Enquiry,
**I want to** close the screen without returning a selection,
**So that** the calling programme or menu is unaffected.

**Priority:** P0 | **Confidence:** High

#### Acceptance Criteria

- **Given** the Course Unit Extension Enquiry is open (in either mode),
  **When** I press Cmd 01 (End),
  **Then** the screen closes and the calling programme receives no changed values.

#### Business Rules Covered
BR-008

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No access control check | SGM638CL does not authenticate the user via SGM580. Any menu user can open this screen. | US-001 |
| Booking code with no description | If a Booking Code is not in the code table, the description is blank. Users cannot identify the booking arrangement from the screen alone. | US-003 |
| Dual-mode behaviour not visible to end users | The same screen looks different depending on how it was opened (Enquiry vs Maintenance). Users unfamiliar with the system may not understand why the selection field is sometimes active and sometimes not. | US-005 |

---

## Considerations for Modernisation

1. Separate the Enquiry and Maintenance mode paths into two distinct entry points with explicit access controls.
2. Add SGM580 authentication to the SGM638CL controller to prevent unauthorised browsing of extension data.
3. Replace the runtime Booking Code lookup (TBLF04) with a database join to improve performance and reduce table maintenance overhead.
4. Add filter capabilities (by Booking Code, by Enrolment Report flag) to aid administrators working with large course unit portfolios.
5. Consider adding a column showing the Course Unit's parent Course Code, to give users more context when browsing.

---

*User stories derived from source analysis of SGM638, SGM638CL, SGM638FM (OPM RPG, IBM i). This programme is read-only in Enquiry mode; no data is created or modified.*
