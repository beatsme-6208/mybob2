# SPM101 — Void Old and Create New Outstanding Deposit
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to manage student deposit records |

---

### US-001: Void an Existing Outstanding Deposit and Create a Replacement

**As a** School Administrator,
**I want to** void an existing outstanding deposit and create a new replacement deposit,
**So that** the student's deposit record is updated to reflect the correct amount or terms.

**Acceptance Criteria:**
- Authority is validated via SGM580
- CMD parameter controls the operation mode
- The SPM101 screen shows the existing deposit details
- On confirmation, the existing deposit is voided and a new deposit is created
- Both operations complete as a single transaction
- The student's outstanding balance is updated accordingly

---

### US-002: Cancel Without Changes

**As a** School Administrator,
**I want to** exit the deposit maintenance screen without committing changes,
**So that** no unintended deposit modifications occur.

**Acceptance Criteria:**
- The user can cancel from the SPM101 screen
- No deposit records are voided or created
- The user is returned to the calling menu
