# User Stories: Studio Booking Extract By Period

**Module:** Studio Booking Extract By Period
**Primary Program:** SRM536 (CL: SRM536CL)
**Menu Option S No:** 67

---

## US-SRM536-001: Enter Date Range for Extract

**As a** School user,
**I want to** enter a From date and a To date for the studio booking extract,
**So that** I can retrieve booking data for a specific period.

**Acceptance Criteria:**
- Both Date From and Date To fields are mandatory in DDMMYYYY format.
- Blank or zero values trigger an error message.

---

## US-SRM536-002: Validate Date Format

**As a** system rule,
**I want to** validate that both dates are in correct DDMMYYYY format and within a valid year range,
**So that** invalid dates do not produce incorrect extract data.

**Acceptance Criteria:**
- Invalid DDMMYYYY format triggers error "Date not valid format".
- Out-of-range year values trigger the year range error from DAT506.
- Both Date From and Date To are validated independently.

---

## US-SRM536-003: Schedule Deferred Submission

**As a** School user,
**I want to** optionally enter a scheduled run date and time,
**So that** the extract job runs during off-peak hours.

**Acceptance Criteria:**
- If a run date and time are entered, SBMJOB uses SCDDATE and SCDTIME.
- If no schedule is entered, the job submits immediately.

---

## US-SRM536-004: Submit Extract Job

**As a** School user,
**I want to** press Accept to submit the Studio Booking Extract job,
**So that** the booking data for the selected period is extracted.

**Acceptance Criteria:**
- SBMJOB submits SRM535JQ with the From and To dates as 8-character YYYYMMDD strings.
- MSGJOBQ notifies the user that job 'SRM535JQ' has been submitted.

---

## US-SRM536-005: Cancel Without Submitting

**As a** School user,
**I want to** press Cmd 01 to exit the parameter screen without submitting a job,
**So that** I can cancel if I change my mind.

**Acceptance Criteria:**
- Pressing Cmd 01 exits without submitting a job.
