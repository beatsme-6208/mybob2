# STC572 — Active Student Listing
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who submit and review active student listings |
| School Manager | Management staff who use the listing for administrative purposes |

---

### US-001: Generate a Listing of All Active Students

**As a** School Administrator,
**I want to** generate a list of all active students at the school,
**So that** I have an up-to-date record of current enrolment.

**Acceptance Criteria:**
- Authority is validated via SGM580 before the report runs
- The report lists all students with active status
- The report is produced as a spool file for printing

---

### US-002: Review the Printed Active Student List

**As a** School Manager,
**I want to** review the printed active student listing,
**So that** I can verify enrolment numbers and student status.

**Acceptance Criteria:**
- The listing clearly identifies active students
- Student names and relevant details are shown
- The report is associated with the correct school
