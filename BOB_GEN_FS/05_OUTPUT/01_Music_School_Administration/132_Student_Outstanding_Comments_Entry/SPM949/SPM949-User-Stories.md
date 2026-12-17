# SPM949 — Student Outstanding Comments Entry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who manage student outstanding balance records |

---

### US-001: Add or Update Comments Against a Student with an Outstanding Balance

**As a** School Administrator,
**I want to** add or update a comment against a student's outstanding balance record,
**So that** I can document payment history, promises, or relevant notes.

**Acceptance Criteria:**
- STUDN parameter identifies the specific student
- The SPM949 screen shows the student's outstanding details and existing comments
- The user can enter or edit comment text
- On save, the comment is written to the database

---

### US-002: Review Existing Comments for a Student

**As a** School Administrator,
**I want to** review existing comments on a student's outstanding balance record,
**So that** I have context before making contact or escalating the account.

**Acceptance Criteria:**
- The SPM949 screen displays existing comment history for the student
- Comments are shown in date order
- The user can read comments without being required to modify them
