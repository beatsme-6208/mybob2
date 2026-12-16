# On Demand Course Unit Enquiry
## User Stories

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM578 -- On Demand Course Unit Enquiry
**Document Standard:** Business View v2

---

## Table of Contents

1. Document Overview
2. Epic Map
3. User Story Inventory
4. User Stories -- Epic 1: Access and Security
5. User Stories -- Epic 2: Screen Navigation
6. User Stories -- Epic 3: Browse and Locate Course Units
7. User Stories -- Epic 4: Search

---

## 1. Document Overview

This document defines the user stories for the On Demand Course Unit Enquiry module. The module allows school staff to browse the list of On Demand course units, view their valid period, number of lessons, and lesson duration. The screen is read-only.

**Total Stories:** 6
**Total Epics:** 4
**Program:** SGM578 / SGM578CL
**Screen:** On Demand Course Unit Enquiry (DDS record format: SCRN1)

---

## 2. Epic Map

| Epic | Title | Stories |
|---|---|---|
| E-01 | Access and Security | US-001 |
| E-02 | Screen Navigation | US-002, US-003 |
| E-03 | Browse and Locate Course Units | US-004, US-005 |
| E-04 | Search | US-006 |

---

## 3. User Story Inventory

| ID | Title | Epic | Priority |
|---|---|---|---|
| US-001 | Authenticate before accessing enquiry | E-01 | High |
| US-002 | View screen header with school name and date | E-02 | Medium |
| US-003 | Return to menu | E-02 | Medium |
| US-004 | Browse On Demand course units | E-03 | High |
| US-005 | Navigate to a specific course unit by code | E-03 | Medium |
| US-006 | Search for a course unit using the popup | E-04 | Medium |

---

## 4. User Stories -- Epic 1: Access and Security

### US-001: Authenticate before accessing enquiry

**As a** school staff member,
**I want** the system to verify that I am an authorised school user before showing me the On Demand Course Unit Enquiry,
**So that** only school staff with valid access can view the course unit information.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am a registered school user with access level 1 or higher | I select the On Demand Course Unit Enquiry from the menu | The enquiry screen opens and I can browse course units |
| AC-002 | I am not a registered school user, or my access level is below the required minimum | I select the menu option | The enquiry screen does not open; I am returned to the previous menu |

**User Interface:** Authentication is performed by the system automatically before the On Demand Course Unit Enquiry screen (green-screen title: 'On Demand Course Unit Enquiry', DDS record format: SCRN1) is displayed. The user does not interact with the authentication step directly.

**Business Rules:** BR-001, BR-002

---

## 5. User Stories -- Epic 2: Screen Navigation

### US-002: View screen header with school name and date

**As a** school staff member using the On Demand Course Unit Enquiry,
**I want** to see the school name and today's date displayed in the screen header,
**So that** I can confirm I am viewing data for the correct school and that the information is current.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I open the On Demand Course Unit Enquiry screen | The screen is displayed | The school name appears in the header in reverse image; today's date appears in DD/MM/YYYY format in the top-right area |

**User Interface:** The screen header (DDS record format: SCRN1) displays:
- School name at the top centre of the screen (reverse image, white)
- Current system date in DD/MM/YYYY format (yellow, high intensity) at top right
- Current time at top right next to the date

**Business Rules:** BR-013

---

### US-003: Return to menu

**As a** school staff member using the On Demand Course Unit Enquiry,
**I want** to press Cmd01 to close the enquiry and return to the previous menu,
**So that** I can exit without having to cancel or confirm anything.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | I am on the On Demand Course Unit Enquiry screen | I press Cmd01 | The enquiry screen closes and I am returned to the calling menu |

**User Interface:** Cmd01 label reads 'Cmd 01 = Return' in the command bar at the bottom of the screen (DDS record format: SCRN3).

**Business Rules:** BR-003

---

## 6. User Stories -- Epic 3: Browse and Locate Course Units

### US-004: Browse On Demand course units

**As a** school staff member,
**I want** to see a scrollable list of all On Demand course units with their valid period, number of lessons, and lesson duration,
**So that** I can quickly understand what On Demand courses are available and their key parameters.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | The On Demand Course Unit Enquiry screen is open | The screen is first displayed | A list of up to 15 On Demand course units is shown, ordered alphabetically by course unit short name |
| AC-002 | There are more than 15 On Demand course units | I press the Roll Up key | The next page of up to 15 course units is displayed |
| AC-003 | I am not on the first page | I press the Roll Down key | The previous page of course units is displayed |
| AC-004 | I am on the last page of the list | I press Roll Up | The Roll Up key has no effect (it is disabled at the end of the list) |
| AC-005 | There are no On Demand course units configured | The screen is displayed | The list is empty |

**User Interface:** Each row in the list (DDS record format: SCRN2 subfile rows within SCRN1) shows:
- Course unit short name (red)
- Full course unit description
- Valid period in months (e.g. '  6 mths')
- Number of lessons (numeric)
- Lesson duration in decimal hours (e.g. '1.50 hrs')

The command bar (DDS record format: SCRN3) shows 'Roll Keys to Page' in green.

**Business Rules:** BR-004, BR-006, BR-007, BR-009, BR-011, BR-012

---

### US-005: Navigate to a specific course unit by code

**As a** school staff member,
**I want** to type a course unit short name in the 'Course Unit Code' field and press Enter,
**So that** the list immediately jumps to the alphabetical position of that course unit without scrolling through all records.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | The 'Course Unit Code' field is blank or populated | I type a course unit short name and press Enter | The list repositions to show On Demand course units from the nearest alphabetical match of the entered code |
| AC-002 | I type a code that exactly matches a known course unit short name | I press Enter | The screen header shows the matching course unit's description and unit number; the list starts at that course unit |
| AC-003 | I type a code that does not exactly match any course unit | I press Enter | The list repositions to the nearest alphabetical match; the header description field is blank |
| AC-004 | I clear the 'Course Unit Code' field (leave it blank) and press Enter | The screen refreshes | The list repositions to show all On Demand course units from the beginning |

**User Interface:** 'Course Unit Code' is an input field on the SCRN1 control record. The resolved course description appears to the right of the field (pink) when an exact match is found.

**Business Rules:** BR-008, BR-009

---

## 7. User Stories -- Epic 4: Search

### US-006: Search for a course unit using the popup

**As a** school staff member,
**I want** to press Cmd03 to open a course unit search popup,
**So that** I can find a course unit interactively by browsing or searching, then jump directly to it in the enquiry list.

**Acceptance Criteria:**

| # | Given | When | Then |
|---|---|---|---|
| AC-001 | The On Demand Course Unit Enquiry screen is open | I press Cmd03 | The course unit search popup opens, with the current 'Course Unit Code' field value pre-populated as the initial search term |
| AC-002 | I select a course unit from the search popup | The popup closes | The enquiry screen repositions to show that course unit; the 'Course Unit Code' field is updated with the selected short name, and the header shows the course description and unit number |
| AC-003 | I exit the search popup without selecting a record | The popup closes | The enquiry screen is unchanged |

**User Interface:** Cmd03 is labelled 'Cmd 03 = Srch Course Unit' in the command bar (DDS record format: SCRN3). The search popup is a separate interactive screen provided by an external search program.

**Business Rules:** BR-005, BR-010

---

*End of On Demand Course Unit Enquiry User Stories*
*Generated: December 2026*
