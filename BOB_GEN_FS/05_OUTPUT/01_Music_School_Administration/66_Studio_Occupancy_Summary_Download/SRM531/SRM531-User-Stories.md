# User Stories: Studio Occupancy Summary Download

**Module:** Studio Occupancy Summary Download
**Primary Program:** SRM531 (CL: SRM531CL)
**Menu Option S No:** 66

---

## US-SRM531-001: Select Report Month

**As a** School user,
**I want to** enter a report month on the parameter screen,
**So that** the download covers the occupancy data for that specific month.

**Acceptance Criteria:**
- The report month field is mandatory; a blank or zero value triggers an error.
- The accepted month is passed to each batch download job submitted.

---

## US-SRM531-002: Select Multiple Schools

**As a** School user,
**I want to** press Cmd B to select multiple school stores from the main screen,
**So that** I can include several stores in a single download run.

**Acceptance Criteria:**
- Pressing Cmd B opens the SST632 multi-school selection screen.
- If multiple schools are selected, the school field shows "Multiple" and is write-protected.
- Selected store keys are written to WRKDLC.

---

## US-SRM531-003: Select Individual Schools Via SRM532

**As a** School user,
**I want to** be prompted to select stores one at a time via SRM532 after the main screen is accepted,
**So that** I can submit a separate download job per store.

**Acceptance Criteria:**
- After the main screen is accepted, SRM532 is called in a loop for each additional store.
- Cancelling from SRM532 ends the loop.
- Each accepted store triggers a separate SBMJOB for SRM533JQ.

---

## US-SRM531-004: Submit Per-Store Download Jobs

**As a** School user,
**I want to** have a batch download job submitted for each selected store,
**So that** each store's occupancy summary data is extracted independently.

**Acceptance Criteria:**
- Each selected store triggers SBMJOB to SRM533JQ with the report month and store number.
- After all stores have been submitted, MSGJOBQ notifies the user as 'Studio_Lst'.

---

## US-SRM531-005: Cancel Without Submitting

**As a** School user,
**I want to** cancel from either the main screen or the store selection screen without submitting any jobs,
**So that** I can exit if I do not want to run the download.

**Acceptance Criteria:**
- Cancelling from SRM531 or SRM532 cleans up the WRKDLC work file and exits.
- No batch jobs are submitted on cancel.
