# SST885 — Cancel On Demand Lesson and Send SMS
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff authorised via SST887 to cancel On Demand lessons |

---

### US-001: Cancel an On Demand Lesson and Trigger SMS Notification

**As a** School Administrator,
**I want to** cancel a scheduled On Demand lesson and notify affected students by SMS,
**So that** students are promptly informed of the cancellation.

**Acceptance Criteria:**
- The user must be authenticated via SST887 (WMTNUM returned, CANCOD validated)
- The work file WRKSSN is allocated before the SST885 screen is displayed
- The SST885 screen shows the lesson details to be cancelled
- The user can review the details before confirming

---

### US-002: Confirm the Cancellation and Submit Batch Jobs

**As a** School Administrator,
**I want to** confirm the cancellation of an On Demand lesson,
**So that** the system processes the cancellation and sends SMS notifications to students.

**Acceptance Criteria:**
- Pressing KG on the SST885 screen confirms the cancellation
- A batch job is submitted to MENU16 option 9325 for cancellation processing
- A second batch job is submitted for SMS notification
- The work file is cleaned up after both jobs are submitted
- Confirmation is shown to the user

---

### US-003: Abort the Cancellation Without Changes

**As a** School Administrator,
**I want to** exit the cancellation screen without committing any changes,
**So that** no lesson is accidentally cancelled.

**Acceptance Criteria:**
- Pressing KA on the SST885 screen aborts the cancellation
- DLTOVR and ZAPMBR are called to clean up WRKSSN
- No cancellation batch job is submitted
- No SMS is sent
- The user is returned to the calling menu
