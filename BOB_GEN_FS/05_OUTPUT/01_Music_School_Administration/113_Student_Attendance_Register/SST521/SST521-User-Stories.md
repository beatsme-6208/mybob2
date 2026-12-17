# SST521 — Student Attendance Register
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who submit and manage attendance register reports |
| Teacher | Staff who review printed attendance records |

---

### US-001: Generate Student Attendance Register

**As a** School Administrator,
**I want to** generate a student attendance register for a specific class or instrument,
**So that** teachers have an accurate record of student attendance.

**Acceptance Criteria:**
- The batch job is submitted with INNBRC to filter by class or instrument
- The report lists all students for the specified class with their attendance status
- Authority is validated via SGM580 before the report runs
- The report is produced as a spool file for printing

---

### US-002: Review Printed Attendance Records

**As a** Teacher,
**I want to** review the printed attendance register,
**So that** I can track and follow up on student absences.

**Acceptance Criteria:**
- The printed register clearly lists student names and attendance status
- Absent students are distinguishable from present students
- The register is associated with the correct class (INNBRC)
