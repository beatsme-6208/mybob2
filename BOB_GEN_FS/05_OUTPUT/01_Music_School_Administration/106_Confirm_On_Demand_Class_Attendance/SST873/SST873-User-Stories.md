# SST873 — Confirm On Demand Class Attendance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who records student attendance for On Demand classes |

---

### US-001: Record Student Attendance for an On Demand Class

**As a** School Administrator,
**I want to** open the attendance confirmation screen for an On Demand class,
**So that** I can record which students attended.

**Acceptance Criteria:**
- The work file is allocated via MBRGET and ADDMBR before the screen is shown
- The SST873 screen displays the class attendance details
- The user can mark attendance before confirming

---

### US-002: Confirm Attendance and Submit Backend Job

**As a** School Administrator,
**I want to** confirm the attendance records entered,
**So that** the system processes attendance data in batch for downstream reporting.

**Acceptance Criteria:**
- Pressing KG on the SST873 screen confirms attendance
- A batch job is submitted to MENU16 option 9325 for attendance processing
- The work file is cleaned up after submission
- The user is notified of successful submission

---

### US-003: Cancel Attendance Entry Without Changes

**As a** School Administrator,
**I want to** exit the attendance screen without saving any changes,
**So that** no incorrect attendance records are created.

**Acceptance Criteria:**
- Pressing KA on the SST873 screen aborts attendance entry
- ZAPMBR removes the work file member
- No batch job is submitted
- No attendance records are updated
- The user is returned to the calling menu
