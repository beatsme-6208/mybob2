# SGM690 -- Course Unit Fee Listing -- User Stories

**Module:** S37 | **Primary Program:** SGM690CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Specifying Report Filters

### US-001 -- Submit a Course Unit Fee Listing Report
**As a** school administrator,
**I want to** select filter criteria and submit the course unit fee listing,
**So that** I receive a printed report of fee information for the selected course units and schools.

**Acceptance Criteria:**
- Given I open the Course Unit Fee Listing screen (green-screen title: 'Print Course Unit Fee Listing'),
- When I fill in the selection fields and press Cmd 07,
- Then the batch report job is submitted to the job queue and a confirmation is shown.

---

### US-002 -- Filter the Report by School
**As a** school administrator,
**I want to** enter a school number to restrict the report to that school,
**So that** the report does not include data from schools I am not interested in.

**Acceptance Criteria:**
- Given I am on the selection screen,
- When I enter a valid, authorised school number,
- Then after submission the report covers only that school's course units.
- And when I leave the school number blank,
- Then the report covers all schools I am authorised for.

---

### US-003 -- Select Multiple Schools Using the Popup
**As a** school administrator with multi-school access,
**I want to** press Cmd 02 to open a school selection popup,
**So that** I can choose several specific schools for the report without entering them one by one.

**Acceptance Criteria:**
- Given I press Cmd 02,
- Then a school selection popup opens and I can select multiple schools;
- And when I return from the popup, the school field shows "Multi-selected" and is locked.

---

### US-004 -- Filter the Report by Course Unit
**As a** school administrator,
**I want to** enter a course unit short name to restrict the report,
**So that** I see fee information for a specific course unit only.

**Acceptance Criteria:**
- Given I enter a course unit short name that exists in the course unit master,
- When I press Cmd 07,
- Then the report covers only that course unit.
- And when I enter a name that does not exist,
- Then an error is shown and submission is blocked.

---

### US-005 -- Select Multiple Course Units Using the Popup
**As a** school administrator,
**I want to** press Cmd 04 to open a multi-course unit selection popup,
**So that** I can choose several specific course units for the report.

**Acceptance Criteria:**
- Given I press Cmd 04,
- Then a course unit selection popup opens;
- And when I return, the course unit field shows "Multi-selected" and is locked.

---

### US-006 -- Filter by Activity Status
**As a** school administrator,
**I want to** choose whether to include active, inactive, or all fee records,
**So that** the report focuses on the records I need.

**Acceptance Criteria:**
- Given I enter Y in the All Active Records field,
- Then only currently active fee records are included.
- Given I enter N,
- Then only inactive records are included.
- Given I leave it blank,
- Then all records regardless of status are included.

---

### US-007 -- Filter by Effective Date and Creation Date Range
**As a** school administrator,
**I want to** enter optional date ranges for effective date and creation date,
**So that** the report covers only the relevant time period.

**Acceptance Criteria:**
- Given I enter a valid Effective Date From value,
- Then only fee records with a start date on or after that date are included.
- And given I enter a creation date range (From and To),
- Then only records created within that range are included.

---

## Epic 2: Scheduling the Batch Report

### US-008 -- Schedule the Report for a Future Time
**As a** school administrator,
**I want to** enter a future run date and time,
**So that** the report runs outside of business hours without my involvement.

**Acceptance Criteria:**
- Given I enter a valid future run date and time,
- When I press Cmd 07,
- Then the batch job is scheduled for that date and time and a confirmation is shown.

---

### US-009 -- Cancel Without Submitting
**As a** school administrator,
**I want to** press Cmd 01 to exit without submitting,
**So that** I can abandon the selection if I change my mind.

**Acceptance Criteria:**
- Given I am on the selection screen,
- When I press Cmd 01,
- Then the screen closes with no job submitted.
