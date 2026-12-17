# User Stories: Studio Occupancy Download By Month

**Module:** Studio Occupancy Download By Month
**Primary Program:** SRM537 (CL: SRM537CL)
**Menu Option S No:** 65

---

## US-SRM537-001: Select Download Period

**As a** School user,
**I want to** enter a Period From and Period To (year/month) on the parameter screen,
**So that** I can download studio occupancy data for a specific date range.

**Acceptance Criteria:**
- Both Period From and Period To fields are mandatory.
- Accepted period values are passed to the batch download job SRM538JQ.

---

## US-SRM537-002: Select Multiple Schools

**As a** School user,
**I want to** press Cmd B to select multiple schools for the download,
**So that** I can produce a consolidated download across several stores.

**Acceptance Criteria:**
- Pressing Cmd B opens the SST632 multi-school selection screen.
- If multiple schools are selected, the school field shows "Multiple" and is write-protected.
- Selected store keys are written to the WRKDLC work file.

---

## US-SRM537-003: Select Multiple Course Codes

**As a** School user,
**I want to** press Cmd D to select multiple course codes,
**So that** I can limit the download to specific courses.

**Acceptance Criteria:**
- Pressing Cmd D opens the SST640 multi-course code selection screen via SGMCCTL1.
- Selected course codes are written to WRKDPT.

---

## US-SRM537-004: Email Prerequisite Check

**As a** system rule,
**I want to** verify the user has an email address before displaying the download screen,
**So that** the downloaded file can be delivered to the user.

**Acceptance Criteria:**
- SGM670 is called to check for a valid email address.
- If the user has no email address, the screen is not shown and the program exits.

---

## US-SRM537-005: Schedule Deferred Submission

**As a** School user,
**I want to** optionally enter a scheduled run date and time,
**So that** the download job runs during off-peak hours.

**Acceptance Criteria:**
- If a run date and time are entered, SBMJOB uses SCDDATE and SCDTIME for deferred submission.
- If no schedule is entered, the job submits immediately.

---

## US-SRM537-006: Submit Download Job

**As a** School user,
**I want to** press Accept to submit the Studio Occupancy Download job,
**So that** the extracted data is available for download.

**Acceptance Criteria:**
- SBMJOB submits SRM538JQ with period from, period to, and work member name.
- MSGJOBQ notifies the user that the job has been submitted as 'Studio_Mth'.
