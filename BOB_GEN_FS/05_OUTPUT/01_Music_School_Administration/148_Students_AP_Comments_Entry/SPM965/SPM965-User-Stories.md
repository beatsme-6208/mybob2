# SPM965 — Students AP Comments Entry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who manage student AP comment records |

---

### US-001: Add or Update Comments Against a Student's AP Records

**As a** School Administrator,
**I want to** add or update a comment against a student's AP record,
**So that** I can document payment arrangements, escalation notes, or relevant history.

**Acceptance Criteria:**
- STUDN parameter identifies the student
- SPM965 screen shows the student's AP details and existing comments
- The user can enter or edit comment text
- On save, the comment record is written

---

### US-002: Review Existing AP Comments for a Student

**As a** School Administrator,
**I want to** review existing comments on a student's AP record,
**So that** I have context before initiating contact or processing AP transactions.

**Acceptance Criteria:**
- SPM965 screen displays existing comment history for the student
- Comments are shown in date order
- The user can read without being required to modify
