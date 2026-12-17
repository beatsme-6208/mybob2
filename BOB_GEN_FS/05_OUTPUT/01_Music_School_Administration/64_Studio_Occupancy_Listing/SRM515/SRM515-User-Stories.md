# User Stories: Studio Occupancy Listing

**Module:** Studio Occupancy Listing
**Primary Program:** SRM515 (CL: SRM515CL)
**Menu Option S No:** 64

---

## US-SRM515-001: Select Report Parameters

**As a** School user,
**I want to** enter a report month, day, and report type selections on the parameter screen,
**So that** I can configure the Studio Occupancy Listing report to match my requirements.

**Acceptance Criteria:**
- The user can enter a report month (YYYYMM format), a day, and up to three report type flags.
- Accepted parameters are passed to the batch report job.

---

## US-SRM515-002: Select Multiple Schools

**As a** School user,
**I want to** press Cmd B to select multiple schools for the report,
**So that** I can produce a consolidated listing across several stores.

**Acceptance Criteria:**
- Pressing Cmd B opens the SST632 multi-school selection screen.
- If multiple schools are selected, the school field shows "Multiple" and is write-protected.
- Selected store keys are written to the WRKDLC work file.

---

## US-SRM515-003: Select Multiple Course Codes

**As a** School user,
**I want to** press Cmd D to select multiple course codes for the report,
**So that** I can limit the listing to specific courses.

**Acceptance Criteria:**
- Pressing Cmd D opens the SST640 multi-course code selection screen.
- If multiple course codes are selected, the course code field shows "Multiple".
- Selected course codes are written to WRKDPT.

---

## US-SRM515-004: Enable Download Mode

**As a** School user,
**I want to** opt to download the report data as a soft-copy Excel file,
**So that** I can perform further analysis offline.

**Acceptance Criteria:**
- The download option is only available if the user has an email address on file (checked via SGM670).
- If no email address exists, the download option is not shown.
- Enabling download passes WDWNYN = 'Y' to the batch job.

---

## US-SRM515-005: Schedule Deferred Submission

**As a** School user,
**I want to** optionally enter a scheduled run date and time,
**So that** the report is submitted during off-peak hours.

**Acceptance Criteria:**
- If a run date and time are entered, SBMJOB uses SCDDATE and SCDTIME for deferred submission.
- If no schedule is entered, the job is submitted immediately.

---

## US-SRM515-006: Submit Batch Report

**As a** School user,
**I want to** press Accept to submit the Studio Occupancy Listing job,
**So that** the report is produced and available in my print queue.

**Acceptance Criteria:**
- On Accept, SBMJOB submits SRM516JQ with the selected parameters.
- MSGJOBQ notifies the user that the job has been submitted.

---

## US-SRM515-007: Cancel Without Submitting

**As a** School user,
**I want to** press Cmd 01 to cancel the parameter screen without submitting a job,
**So that** I can exit if I do not want to run the report at this time.

**Acceptance Criteria:**
- Pressing Cmd 01 exits without submitting a job and cleans up work files.
