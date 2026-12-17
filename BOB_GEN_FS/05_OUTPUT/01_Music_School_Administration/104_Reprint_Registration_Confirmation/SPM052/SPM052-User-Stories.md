# SPM052 — Re-Print Registration Confirmation
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to reprint On Demand registration confirmations |

---

### US-001: Re-Print the On Demand Course Registration Confirmation

**As a** School Administrator,
**I want to** reprint the registration confirmation for an On Demand course,
**So that** a student who lost their original confirmation can receive a replacement copy.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with minimum level 1
- The SPM052 screen shows the registration confirmation details
- The user can confirm the reprint
- On confirmation, a batch job is submitted to print the confirmation
- The confirmation is delivered to the designated printer

---

### US-002: Cancel the Reprint Without Submitting

**As a** School Administrator,
**I want to** exit the reprint screen without submitting,
**So that** no unintended print jobs are sent.

**Acceptance Criteria:**
- The user can cancel from the SPM052 screen
- No batch print job is submitted
- No records are changed
- The user is returned to the calling menu
