# SST734 — Individual Student Card Label Printing
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who print student membership card labels |

---

### US-001: Print a Membership Card Label for an Individual Student

**As a** School Administrator,
**I want to** print a membership card label for a specific student,
**So that** the student has a physical card label for their membership.

**Acceptance Criteria:**
- Authority is validated (SGM580 implied)
- The SST734 screen displays the student details for the label
- The user confirms the label content before printing
- On confirmation, the label is printed to PRT01
- The user receives confirmation of successful print

---

### US-002: Cancel Without Printing

**As a** School Administrator,
**I want to** exit the label printing screen without printing,
**So that** no unintended labels are printed.

**Acceptance Criteria:**
- The user can cancel from the SST734 screen
- No label is sent to PRT01
- The user is returned to the calling menu
