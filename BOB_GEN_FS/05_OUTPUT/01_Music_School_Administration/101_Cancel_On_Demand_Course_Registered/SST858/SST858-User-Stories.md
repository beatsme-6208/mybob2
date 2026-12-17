# SST858 — Cancel On Demand Course Registered
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff member with school-level authority who manages course registrations |

---

### US-001: Cancel a Registered On Demand Course

**As a** School Administrator,
**I want to** select an On Demand course registration and initiate cancellation,
**So that** students who can no longer attend have their registration removed from the system.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with school authority at minimum level 1
- The system allocates a work file (WRKSST) before displaying the cancellation screen
- The SST858 screen displays the registration details to be cancelled
- The user can review the registration before confirming
- If the user presses KA the screen closes without any changes
- The work file is cleaned up on exit regardless of the action taken

---

### US-002: Confirm Cancellation and Trigger Backend Processing

**As a** School Administrator,
**I want to** confirm the cancellation of a course registration,
**So that** the backend system processes the cancellation and downstream jobs are triggered.

**Acceptance Criteria:**
- Pressing KG on the SST858 screen calls SST859 to perform backend cancellation
- SST859 completes before the batch job is submitted
- A batch job is submitted to job queue MENU16 option 9325 after SST859 completes
- The work file member is cleaned up after the batch submission
- The user receives confirmation that the cancellation has been accepted

---

### US-003: Abort Cancellation Without Making Changes

**As a** School Administrator,
**I want to** exit the cancellation screen without committing any changes,
**So that** an accidentally opened cancellation does not affect any records.

**Acceptance Criteria:**
- Pressing KA on the SST858 screen cancels the operation
- DLTOVR and ZAPMBR are called to clean up the work file
- No cancellation record is written
- SST859 is not called
- No batch job is submitted
- The user is returned to the calling menu
