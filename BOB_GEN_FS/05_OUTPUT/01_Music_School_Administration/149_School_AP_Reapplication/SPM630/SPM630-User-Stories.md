# SPM630 — School AP Re-application
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to submit AP re-application requests |

---

### US-001: Submit a School AP Re-application Request

**As a** School Administrator,
**I want to** submit a school AP re-application request,
**So that** an Accounts Payable obligation can be re-applied to the student's account.

**Acceptance Criteria:**
- Authority is validated via SGM580
- Screen 1 collects the primary re-application details
- The user can proceed to Screen 2 after completing Screen 1
- On final confirmation, the re-application record is written

---

### US-002: Complete the Second Screen with Additional Re-application Details

**As a** School Administrator,
**I want to** complete the second screen of the re-application process,
**So that** all required details are captured for the re-application.

**Acceptance Criteria:**
- Screen 2 is accessible only after Screen 1 is completed
- Additional details are entered on Screen 2
- The user can go back or cancel from Screen 2

---

### US-003: Cancel the Re-application Without Changes

**As a** School Administrator,
**I want to** cancel the re-application from either screen,
**So that** no unintended re-application records are created.

**Acceptance Criteria:**
- Cancel exits from either Screen 1 or Screen 2 without changes
- No re-application record is written
- The user is returned to the calling menu
