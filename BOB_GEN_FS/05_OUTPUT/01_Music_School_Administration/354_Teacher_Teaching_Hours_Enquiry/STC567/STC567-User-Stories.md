# Teacher Teaching Hours Enquiry -- User Stories

> **Module:** STC567 | **S No:** 354 | **v2** | **December 2026**

---

## How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 354 | STC567CL |

---

## US-001: View teacher monthly teaching hours

**As** a school administration officer, **I want to** view the peak, non-peak, and Sat/Sun teaching hours by month for a specific teacher, **so that** I can monitor and analyse teaching workload over time.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am an authorised school administration user
- When I enter a valid teacher number and month range
- Then the screen (green-screen title: 'Teacher Teaching Hours Enquiry', DDS record format: SCRN1) displays monthly rows with peak, non-peak, Sat/Sun, and total hours
- And cumulative total hours and monthly average are shown in the header
- And rows with licensee hours are marked with '*'

**Business Rules:** BR-001 to BR-006

**User Interface:** Screen 'Teacher Teaching Hours Enquiry' (DDS: SCRN1/SCRN2/SCRN3). Fields: Teacher Number, Teacher Name, Month From, Month To, No. of Months, Average Hours, Total Hours, LA Peak/Non-Peak Hours, monthly subfile rows.

---

## US-002: Set a date range for the enquiry

**As** a school administration officer, **I want to** specify a Month From and Month To range, **so that** I can focus on a specific teaching period.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the screen is displayed
- When I set Month From and Month To in YYYYMM format and re-submit
- Then the list reflects the specified range
- And errors are shown for invalid or future months

---

## US-003: Drill down to monthly teaching detail

**As** a school administration officer, **I want to** enter 'X' against a month row to view the individual teaching hour records, **so that** I can verify the breakdown for that month.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the monthly list is displayed
- When I enter 'X' next to a month row
- Then STC568 (teaching detail) is displayed for that teacher and month

---

## US-004: Search for a teacher by number

**As** a school administration officer, **I want to** press Cmd 02 to open the teacher search popup, **so that** I can find a teacher by name.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the screen is displayed
- When I press Cmd 02
- Then STC501 (teacher search) is displayed
- And the selected teacher number is returned

---

## Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Licensee hours not broken out per month | The '*' marker shows LA involvement but not the exact LA hours per month. | US-001 |

---

*End of STC567-User-Stories.md*
