# SST946 -- Active/Inactive Student By Course Unit -- User Stories

**Module:** S40 | **Primary Program:** SST946CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Specifying School and Course Unit Filters

### US-001 -- Submit the Student Activity Report
**As a** central administration user,
**I want to** enter selection criteria and submit the active/inactive student report,
**So that** I receive a list of students grouped by course unit showing their activity status
for the specified period.

**Acceptance Criteria:**
- Given I open the Active/Inactive Student By Course Unit screen (green-screen title: 'Active/Inactive Student By Course Unit'),
- When I enter a valid month and press Cmd 07,
- Then the batch report job SST947JQ is submitted to the job queue and a confirmation is shown.

---

### US-002 -- Filter the Report by School
**As a** central administration user,
**I want to** enter a school number to restrict the report,
**So that** the report covers only the school I am interested in.

**Acceptance Criteria:**
- Given I enter a valid, authorised school number,
- When I press Cmd 07,
- Then the report covers only that school's students.
- And when I leave the school number blank,
- Then the report covers all schools.

---

### US-003 -- Select Multiple Schools Using the Popup
**As a** central administration user,
**I want to** press Cmd 02 to open a multi-school selection popup,
**So that** I can choose a specific set of schools without running the report multiple times.

**Acceptance Criteria:**
- Given I press Cmd 02,
- Then the SST632 school selection popup opens;
- And when I return with schools selected, the school field shows "Multi-selected" and is locked.

---

### US-004 -- Filter the Report by Course Unit
**As a** central administration user,
**I want to** enter a course unit short name to restrict the report,
**So that** I focus on a specific course unit's student activity.

**Acceptance Criteria:**
- Given I enter a course unit short name that exists in the course unit master,
- When I press Cmd 07,
- Then the report covers only that course unit.
- And when I enter a course unit whose base course code does not exist,
- Then an error is shown: "Course code does not exist for course unit selected."

---

### US-005 -- Select Multiple Course Units Using the Popup
**As a** central administration user,
**I want to** press Cmd 04 to open a multi-course unit selection popup,
**So that** I can choose a specific subset of course units.

**Acceptance Criteria:**
- Given I press Cmd 04,
- Then the SST633 multi-course unit selection popup opens;
- And when I return with units selected, the course unit field shows "Multi-selected" and is locked.

---

## Epic 2: Specifying the Period and Status Filter

### US-006 -- Enter the Enrolment Month
**As a** central administration user,
**I want to** enter the enrolment month in YYYYMM format,
**So that** the report covers student activity from that month onwards.

**Acceptance Criteria:**
- Given I enter a valid YYYYMM value in the "For The Month" field,
- When I press Cmd 07,
- Then the batch report uses that month as the starting period.
- And when I leave the month blank or enter an invalid value,
- Then an error is shown and submission is blocked.

---

### US-007 -- Filter by Student Activity Status
**As a** central administration user,
**I want to** enter a status code to include only active or only inactive students,
**So that** the report is focused on the population I need to analyse.

**Acceptance Criteria:**
- Given I enter a valid status code (such as A for Active or I for Inactive),
- When I press Cmd 07,
- Then the report includes only students with that status.
- And when I enter "?" in the status field,
- Then the system cycles to the first valid status code and shows its description.

---

## Epic 3: Scheduling and Cancelling

### US-008 -- Schedule the Report for a Future Time
**As a** central administration user,
**I want to** enter a future run date and time for the batch job,
**So that** the report generates during off-peak hours.

**Acceptance Criteria:**
- Given I enter a valid future date and a valid time,
- When I press Cmd 07,
- Then the batch job is scheduled for that date and time.

---

### US-009 -- Return Without Submitting
**As a** central administration user,
**I want to** press Cmd 01 to exit without submitting the job,
**So that** I can abandon the selection if I entered incorrect parameters.

**Acceptance Criteria:**
- Given I am on the selection screen,
- When I press Cmd 01,
- Then the screen closes, both work files (schools and course units) are cleaned up,
  and no job is submitted.
