# SPM854 -- Course Income Extract and Download -- User Stories

**Module:** S35 | **Primary Program:** SPM854CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Submitting the Course Income Extract

### US-001 -- Submit a Course Income Extract for a Specific Month
**As a** finance or operations user,
**I want to** select a reporting month and submit the course income extract job,
**So that** the system generates a downloadable income report for that month.

**Acceptance Criteria:**
- Given I open the Course Income Extract and Download screen (green-screen title: 'Course Income Extract and Download'),
- When I enter a valid YYYYMM value in the Extract Month field and press Cmd 07,
- Then the batch job SPM855JQ is submitted to the designated job queue,
- And a confirmation message is displayed showing the job has been queued.

---

### US-002 -- Cannot Submit Without an Email Address
**As a** system administrator,
**I want to** ensure only users with a registered email address can submit the extract,
**So that** the system has a valid delivery address for the downloaded file.

**Acceptance Criteria:**
- Given I am a user without an email address in the employee master,
- When the Course Income Extract screen opens,
- Then an error message is displayed: "You do not have email address in employee master",
- And the Accept (Cmd 07) button does not submit the job.

---

### US-003 -- Cannot Submit for a Future Month
**As a** finance user,
**I want to** be prevented from extracting income for a future month,
**So that** only completed months can be reported on.

**Acceptance Criteria:**
- Given I am on the extract selection screen,
- When I enter a report month that is later than the current system month and press Cmd 07,
- Then the system shows an error: "Report month must be less than or equal to system month."

---

### US-004 -- Cannot Submit with an Invalid Report Month
**As a** finance user,
**I want to** receive a clear error if I enter an invalid month,
**So that** I do not accidentally submit an extract for a non-existent period.

**Acceptance Criteria:**
- Given I am on the extract selection screen,
- When I enter a blank or invalid YYYYMM value and press Cmd 07,
- Then the system shows the appropriate error message and prevents submission.

---

## Epic 2: Scheduling the Job for a Future Date and Time

### US-005 -- Schedule the Extract to Run at a Specific Date and Time
**As a** finance user,
**I want to** enter a future run date and time to schedule the extract,
**So that** the job runs outside of business hours without manual intervention.

**Acceptance Criteria:**
- Given I am on the extract selection screen,
- When I enter a valid future run date in DD/MM/YYYY format and a valid run time in HH:MM:SS format,
- Then the batch job is submitted with that scheduled date and time.
- And after submission, a confirmation message is displayed.

---

### US-006 -- Cannot Schedule with an Invalid or Past Run Date
**As a** finance user,
**I want to** be prevented from entering a past or invalid run date,
**So that** the job is not submitted with an unexecutable schedule.

**Acceptance Criteria:**
- Given I am on the extract selection screen,
- When I enter a run date that is before the current date, or is not a valid calendar date,
- Then the system shows an error and prevents submission.

---

### US-007 -- Cannot Schedule with an Invalid Run Time
**As a** finance user,
**I want to** receive a clear error if I enter an invalid run time,
**So that** the scheduled job has a valid execution time.

**Acceptance Criteria:**
- Given I am on the extract selection screen,
- When I enter a run time outside the range 000000 to 235959, or with minutes/seconds
  greater than 59, or a time that has already passed today,
- Then the system shows an error and prevents submission.

---

## Epic 3: Cancelling

### US-008 -- Return Without Submitting
**As a** finance user,
**I want to** press Cmd 01 to exit the screen without submitting any job,
**So that** I can cancel if I realise the wrong month was entered.

**Acceptance Criteria:**
- Given I am on the extract selection screen,
- When I press Cmd 01,
- Then the screen closes with no batch job submitted.
