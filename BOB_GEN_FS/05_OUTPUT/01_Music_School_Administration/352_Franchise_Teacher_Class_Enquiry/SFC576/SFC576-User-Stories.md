# Franchise Teacher Class Enquiry -- User Stories

> **Module:** Franchise Teacher Class Enquiry (SFC576)
> **Document Version:** v2 (Business View)
> **Generated:** December 2026

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the enquiry |
| Epic 2: Finding and Browsing Classes | US-002, US-003, US-004, US-005, US-006, US-009 | Filtering the class list |
| Epic 3: Viewing Class Information | US-007, US-008 | Drill-down actions |

---

## How to Access This Module

This module is accessed from the School Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 352 | SFC576CL |

---

## Epic 1: Access and Security

---

### US-001: Open the Franchise Teacher Class Enquiry

**User Story:**
As a school administration officer,
I want to open the Franchise Teacher Class Enquiry screen for a specific teacher,
so that I can view all the classes that teacher is conducting across franchise school locations.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am a system user with access to this menu option
- When I open the enquiry
- Then the screen (green-screen title: 'Teacher Franchisee Class Enquiry', DDS record format: SCRN1) is displayed with the teacher number field ready for entry
- And the class status filter defaults to the standard active status code from the reference table
- And the franchise identifier defaults to the first franchise with a royalty record

**Business Rules Covered:** BR-001, BR-002

**User Interface:**
- Screen name: Franchise Teacher Class Enquiry (green-screen title: 'Teacher Franchisee Class Enquiry', DDS record format: SCRN1/SCRN2/SCRN3)
- Mode: Key Entry / Subfile Results
- Fields visible: Teacher Number, Teacher Name, Franchise Id, School Number, Course Unit, Month, Day Code, Class Status
- Action keys: Cmd 01 = Return, Cmd 02 = Search Teacher, Cmd 03 = Course Unit search, Cmd 04 = School search, Roll Up = next page

---

## Epic 2: Finding and Browsing Classes

---

### US-002: Filter the class list by franchise and school location

**User Story:**
As a school administration officer,
I want to filter the class list by franchise identifier and optionally by school number,
so that I can focus on classes at a specific franchise school location.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I have entered a valid teacher number
- When I enter a franchise identifier (and optionally a school number) and re-submit
- Then the class list is filtered to show only classes at that franchise school
- And if I press Cmd 04 I can search for a school using the school search popup

**Business Rules Covered:** BR-003

---

### US-003: Filter the class list by course unit

**User Story:**
As a school administration officer,
I want to filter the class list to a specific course unit,
so that I can quickly find all classes the teacher runs for a particular course.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I have entered a valid teacher number
- When I enter a course unit short name and re-submit
- Then only classes for that course unit are shown
- And if I press Cmd 03 I can search for a course unit using the course unit search popup
- And if the course unit short name is invalid, an error message is displayed

**Business Rules Covered:** BR-004

---

### US-004: Filter the class list by teaching month

**User Story:**
As a school administration officer,
I want to filter the class list by teaching month,
so that I can review what classes were or will be run in a particular month.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I have entered a valid teacher number
- When I enter a month in YYYYMM format and re-submit
- Then only classes scheduled for that month are shown
- And if the month value is not a valid calendar month, an error message is displayed

**Business Rules Covered:** BR-005

---

### US-005: Filter the class list by day of week

**User Story:**
As a school administration officer,
I want to filter the class list to a specific day of the week,
so that I can review the teacher's schedule for a particular day.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I have entered a valid teacher number
- When I enter a valid day code and re-submit
- Then only classes on that day of the week are shown
- And the '?' prompt shows the first available day code from the reference table
- And if the day code is invalid, an error message is displayed

**Business Rules Covered:** BR-006

---

### US-006: Filter the class list by class status

**User Story:**
As a school administration officer,
I want to filter the class list to show active classes, inactive classes, or all classes,
so that I can focus on the relevant class status for my review.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I have entered a valid teacher number
- When I set the class status filter to Active, Inactive, or blank (all)
- Then the class list reflects the selected status category
- And the '?' prompt shows the first available status value from the reference table
- And if the status code is invalid, an error message is displayed

**Business Rules Covered:** BR-007

---

### US-009: Search for a teacher by number

**User Story:**
As a school administration officer,
I want to press Cmd 02 to open a teacher search popup,
so that I can find and select a teacher by name when I do not know the exact teacher number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the class enquiry screen is displayed
- When I press Cmd 02
- Then the teacher search popup (STC501) is displayed
- And when I select a teacher, their number is returned and the class list is refreshed

**Business Rules Covered:** BR-001, BR-002

---

## Epic 3: Viewing Class Information

---

### US-007: View class details

**User Story:**
As a school administration officer,
I want to enter 'L' against a class row to open the class detail screen,
so that I can view the full details of that class including schedule and location.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the class list is displayed with at least one record
- When I enter 'L' in the selection column next to a class row
- Then the class detail screen (SFC573) is displayed for that franchise school and class

**Business Rules Covered:** BR-008

---

### US-008: View students enrolled in a class

**User Story:**
As a school administration officer,
I want to enter 'S' against a class row to view the enrolled students,
so that I can confirm who is attending a specific franchisee class.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the class list is displayed with at least one record
- When I enter 'S' in the selection column next to a class row
- Then the student list screen (SFC574) is displayed showing all students in that class

**Business Rules Covered:** BR-009

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No authorisation check | SFC576CL does not perform an access level check. Any menu user can access this enquiry. | US-001 |
| Error message typos | Eight error messages contain the word "eneter" (typo). These will appear on screen as-is. | US-002 to US-006 |
| Franchise ID required | If no franchise master records exist with a royalty flag, the default franchise ID will be zero and results may be empty. | US-001 |

---

## Considerations for Modernisation

1. Add authorisation check to SFC576CL (call SGM580) to enforce minimum access level.
2. Correct the eight "eneter" typos in error messages.
3. Replace '?' lookups with dropdown lists or value helpers in a modern web interface.
4. Replace subfile page-forward with server-side pagination.
5. Present franchise/school as a hierarchical selector to reduce filter entry errors.

---

*End of SFC576-User-Stories.md*
