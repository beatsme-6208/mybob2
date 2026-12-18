# Teaching Day Vs Deployment Hours Enquiry -- User Stories

> **Module:** STC836 | **S No:** 355 | **v2** | **December 2026**

---

## How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 355 | STC836CL |

---

## US-001: View teaching day vs deployment hours for a school

**As** a school administration officer, **I want to** compare potential, deployable, and actual teaching hours by day of week for each teacher at a school, **so that** I can assess deployment efficiency.

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am an authorised school administration user
- When I specify a teaching month and school base
- Then the screen (green-screen title: 'Teaching Days Vs Deployment Hrs Enquiry', DDS record format: SCRN1) shows each teacher with 3 rows: potential hours (pink), deployable hours (green), and actual student hours (white), broken down by Mon-Sun
- And each teacher row shows a total column and a licensee indicator

**Business Rules:** BR-001, BR-002, BR-003

**User Interface:** Screen 'Teaching Days Vs Deployment Hrs Enquiry' (DDS: SCRN1/SCRN2/SCRN3). Fields: Teaching Month, School Base, Course Base, Course Code, Teacher Number. Cmd 01=Return, Cmd 02=School Base search, Cmd 03=Course Base search, Cmd 04=Course Code search, Cmd 06=Toggle view.

---

## US-002: Filter by course base

**As** a school administration officer, **I want to** filter the list to a specific course base, **so that** I can review deployment for a particular course category.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the screen is displayed
- When I enter a course base number and re-submit
- Then only teachers assigned to that course base are shown
- And I can press Cmd 03 to search for a course base

---

## US-003: Filter by course code

**As** a school administration officer, **I want to** filter the list to a specific course code, **so that** I can review deployment for a particular course.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the screen is displayed
- When I enter a course code and re-submit
- Then only teachers assigned to that course are shown

---

## US-004: Filter by individual teacher

**As** a school administration officer, **I want to** view the deployment comparison for a single teacher, **so that** I can focus on one teacher's workload.

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given the screen is displayed
- When I enter a teacher number
- Then only that teacher's rows are shown

---

## US-005: Toggle expanded view

**As** a school administration officer, **I want to** press Cmd 06 to toggle between compact and expanded views, **so that** I can see all 3 rows per teacher or just the summary.

**Priority:** P1 | **Confidence:** High

---

## US-006: Drill down to school detail

**As** a school administration officer, **I want to** enter 'S' against a teacher row to view the school detail, **so that** I can see more information about that teacher's school assignment.

**Priority:** P1 | **Confidence:** Medium

---

## US-007: Drill down to teacher fee code

**As** a school administration officer, **I want to** enter 'F' against a teacher row to view the fee code, **so that** I can verify the teacher's payment classification.

**Priority:** P1 | **Confidence:** Medium

---

*End of STC836-User-Stories.md*
