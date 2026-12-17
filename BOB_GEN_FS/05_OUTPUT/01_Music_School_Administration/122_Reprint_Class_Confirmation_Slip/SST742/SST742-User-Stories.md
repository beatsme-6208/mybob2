# SST742 — Re-print Class Confirmation Slip
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who reprint class confirmation slips for students |

---

### US-001: Re-Print a Class Confirmation Slip for a Student

**As a** School Administrator,
**I want to** reprint a class confirmation slip for a student who has lost theirs,
**So that** the student has a replacement confirmation of their class registration.

**Acceptance Criteria:**
- The SST742 screen displays the class confirmation details
- The user confirms the reprint before printing
- On confirmation, the slip is printed to PRT01
- The user receives confirmation of successful print

---

### US-002: Cancel Without Printing

**As a** School Administrator,
**I want to** exit the reprint screen without printing,
**So that** no unintended slips are printed.

**Acceptance Criteria:**
- The user can cancel from the SST742 screen
- No slip is sent to PRT01
- The user is returned to the calling menu
