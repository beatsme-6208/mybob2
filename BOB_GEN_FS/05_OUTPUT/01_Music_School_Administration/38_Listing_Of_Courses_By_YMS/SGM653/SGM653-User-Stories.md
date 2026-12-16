# SGM653 -- Listing of Courses Conducted by YMS -- User Stories

**Module:** S38 | **Primary Program:** SGM653CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Specifying Report Criteria

### US-001 -- Submit the Course Location Listing Report
**As a** school administrator or curriculum coordinator,
**I want to** select a course code and submit the listing report,
**So that** I receive a printed list of all courses conducted at YMS locations.

**Acceptance Criteria:**
- Given I open the Listing of Courses Conducted by YMS screen (green-screen title: 'List Of Courses Conducted By Location'),
- When I press Cmd 07 with or without a course code entered,
- Then the batch job SGM653JQ is submitted to the job queue and a confirmation is shown.

---

### US-002 -- Filter the Report by Course Code
**As a** school administrator,
**I want to** enter a course short name to restrict the report to that course,
**So that** I receive a focused report rather than a listing of all courses.

**Acceptance Criteria:**
- Given I enter a valid course short name that exists in the course master,
- When I press Cmd 07,
- Then the report covers only that course.
- And when I enter a course short name that does not exist,
- Then an error is shown and submission is blocked.
- And when I leave the course code blank,
- Then all courses are included in the report.

---

### US-003 -- Select Multiple Course Codes Using the Popup
**As a** curriculum coordinator,
**I want to** press Cmd 02 to open a multi-course selection popup,
**So that** I can choose several specific courses for the report without running it multiple times.

**Acceptance Criteria:**
- Given I press Cmd 02,
- Then the SST640 course selection popup opens and I can select multiple codes;
- And when I return, the course field shows "Multi-selected" and is locked for direct entry.
- And when I press Cmd 02 again,
- Then the multi-select is cleared and I can enter a single course code directly.

---

## Epic 2: Scheduling the Report

### US-004 -- Schedule the Report for a Future Time
**As a** school administrator,
**I want to** enter a future run date and time for the report submission,
**So that** the report generates outside of peak business hours.

**Acceptance Criteria:**
- Given I enter a valid future date in DD/MM/YYYY format and a valid time in HH:MM:SS format,
- When I press Cmd 07,
- Then the batch job is scheduled for that date and time.
- And a confirmation message is shown.

---

### US-005 -- Cannot Schedule with an Invalid or Past Date
**As a** school administrator,
**I want to** receive an error if I enter a past or invalid run date,
**So that** the job is not submitted with an unexecutable schedule.

**Acceptance Criteria:**
- Given I enter a run date that is before today, or is not a valid calendar date,
- When I press Cmd 07,
- Then an error is shown and the job is not submitted.

---

## Epic 3: Cancelling

### US-006 -- Return Without Submitting
**As a** school administrator,
**I want to** press Cmd 01 to exit without submitting,
**So that** I can abandon the selection if I change my mind.

**Acceptance Criteria:**
- Given I am on the selection screen,
- When I press Cmd 01,
- Then the screen closes with no job submitted.
