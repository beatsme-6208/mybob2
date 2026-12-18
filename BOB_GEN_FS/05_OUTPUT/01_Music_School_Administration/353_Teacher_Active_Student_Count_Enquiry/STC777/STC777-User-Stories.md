# Teacher Active Student Count Enquiry -- User Stories

> **Module:** Teacher Active Student Count Enquiry (STC777)
> **Document Version:** v2 (Business View)
> **Generated:** December 2026

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the enquiry |
| Epic 2: Finding and Browsing Counts | US-002, US-004 | Setting filters |
| Epic 3: Viewing Detail | US-003 | Drill-down |

---

## How to Access This Module

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 353 | STC777CL |

---

## Epic 1: Access and Security

---

### US-001: View teacher monthly active student counts

**User Story:**
As a school administration officer,
I want to view the number of active students taught by a specific teacher over a range of months,
so that I can monitor the teacher's student load over time.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am an authorised school administration user (school domain, minimum level 1)
- When I enter a valid teacher number and a valid date range
- Then the screen (green-screen title: 'Teacher Active Student Count Enquiry', DDS record format: SCRN1) displays a list of months with peak, non-peak, and Sat/Sun student counts
- And a grand total and monthly average are shown in the header

**Business Rules Covered:** BR-001, BR-002

**User Interface:**
- Screen name: Teacher Active Student Count Enquiry (green-screen title: 'Teacher Active Student Count Enquiry', DDS record format: SCRN1/SCRN2/SCRN3)
- Mode: Key Entry / Subfile Results
- Fields visible: Teacher Number, Teacher Name, Month From, Month To, No. of Months, Average Count, monthly rows (Year/Month, Peak, Non-Peak, Sat/Sun, Total)
- Action keys: Cmd 01 = Return, Cmd 02 = Search Teacher

---

## Epic 2: Finding and Browsing Counts

---

### US-002: Set a date range for the enquiry

**User Story:**
As a school administration officer,
I want to set a Month From and Month To range for the student count enquiry,
so that I can focus on a specific period of the teacher's history.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the enquiry screen is displayed
- When I set Month From and Month To in YYYYMM format and re-submit
- Then the list shows only months within the specified range
- And the month count and average are recalculated
- And if Month To is later than the current system month, an error is shown
- And if Month From is later than Month To, an error is shown

**Business Rules Covered:** BR-003, BR-004, BR-005

---

### US-004: Search for a teacher by number

**User Story:**
As a school administration officer,
I want to press Cmd 02 to open a teacher search popup,
so that I can find and select a teacher without knowing the exact teacher number.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the enquiry screen is displayed
- When I press Cmd 02
- Then the teacher search popup (STC501) is displayed
- And when I select a teacher, their number is returned and the count list is refreshed

**Business Rules Covered:** BR-001

---

## Epic 3: Viewing Detail

---

### US-003: Drill down to student detail for a month

**User Story:**
As a school administration officer,
I want to enter 'X' against a monthly row to view the individual students counted for that month,
so that I can verify or investigate the student counts.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the monthly count list is displayed
- When I enter 'X' against a month row
- Then the student detail screen (STC778) is displayed for that teacher and month

**Business Rules Covered:** BR-006

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| 88-month range cap | Date ranges exceeding 88 months are silently adjusted. Users may not be informed. | US-002 |
| Read-only module | No data is written or deleted. | All |

---

## Considerations for Modernisation

1. The 88-month cap should be configurable and communicated to users.
2. Replace the month-range text fields with a calendar date picker.
3. Implement STC778 drill-down as a navigation link.
4. Present peak/non-peak/Sat-Sun data as a bar chart in a dashboard.

---

*End of STC777-User-Stories.md*
