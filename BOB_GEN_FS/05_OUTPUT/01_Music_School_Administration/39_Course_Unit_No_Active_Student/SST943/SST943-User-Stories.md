# SST943 -- Course Unit With No Active Student -- User Stories

**Module:** S39 | **Primary Program:** SST943CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Specifying Report Parameters

### US-001 -- Submit the No Active Student Report
**As a** central administration user,
**I want to** enter a cut-off date and submit the report,
**So that** I receive a list of course units that had no active students as at that date.

**Acceptance Criteria:**
- Given I open the Course Unit With No Active Student screen (green-screen title: 'Course Unit With No Active Student'),
- When I enter a valid cut-off date and press Cmd 07,
- Then the batch report job SST944JQ is submitted to the job queue and a confirmation is shown.

---

### US-002 -- Use the Default Cut-Off Date
**As a** central administration user,
**I want to** see today's date pre-filled as the cut-off date,
**So that** I can quickly run the report for the current date without manual entry.

**Acceptance Criteria:**
- Given I open the selection screen,
- When the screen loads,
- Then the "No Active Student After Cut-off Date" field defaults to the current system date.

---

### US-003 -- Enter a Specific Cut-Off Date
**As a** central administration user,
**I want to** override the default cut-off date with a past date,
**So that** I can produce a historical snapshot of which course units had no active students
on a specific day in the past.

**Acceptance Criteria:**
- Given the screen shows today as the default cut-off date,
- When I enter a different valid date in DD/MM/YYYY format and press Cmd 07,
- Then the report uses my entered date.
- And when I enter a blank or invalid date,
- Then an error is shown and submission is blocked.

---

### US-004 -- Filter the Report by Course Unit
**As a** central administration user,
**I want to** enter a course unit short name to restrict the report to that unit,
**So that** I can quickly check a specific course unit's student activity status.

**Acceptance Criteria:**
- Given I enter a course unit short name that exists in the course unit master,
- When I press Cmd 07,
- Then the report covers only that course unit.
- And when I enter a name that does not exist,
- Then an error is shown: "Course unit selected does not exist."

---

### US-005 -- Select Multiple Course Units Using the Popup
**As a** central administration user,
**I want to** press Cmd 02 to open a multi-course unit selection popup,
**So that** I can select a specific subset of course units for the report.

**Acceptance Criteria:**
- Given I press Cmd 02,
- Then the SST633 multi-course unit selection popup opens;
- And when I return with units selected, the course unit field shows "Multi-selected" and is locked.

---

## Epic 2: Scheduling the Report

### US-006 -- Schedule the Report for a Future Time
**As a** central administration user,
**I want to** enter a future run date and time,
**So that** the report generates during off-peak hours without my manual involvement.

**Acceptance Criteria:**
- Given I enter a valid future date and time,
- When I press Cmd 07,
- Then the batch job is scheduled for that date and time and a confirmation is shown.

---

## Epic 3: Cancelling

### US-007 -- Return Without Submitting
**As a** central administration user,
**I want to** press Cmd 01 to exit without submitting,
**So that** I can abandon the selection if I entered incorrect parameters.

**Acceptance Criteria:**
- Given I am on the selection screen,
- When I press Cmd 01,
- Then the screen closes, work files are cleaned up, and no job is submitted.
