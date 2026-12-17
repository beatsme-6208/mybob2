# SPM727 — CHQ/GIRO Refund Request Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to maintain CHQ/GIRO refund requests |

---

### US-001: Create or Maintain a CHQ/GIRO Refund Request

**As a** School Administrator,
**I want to** create or maintain a CHQ/GIRO refund request,
**So that** eligible students receive their refunds via cheque or GIRO.

**Acceptance Criteria:**
- Authority is validated via SGM580
- REFTXN, RSTS ('R'), and BCH# parameters are accepted
- SPM727 screen allows entry or review of refund request details
- On confirmation, the refund request record is written

---

### US-002: Cancel the Refund Request Entry Without Changes

**As a** School Administrator,
**I want to** exit the refund request screen without committing,
**So that** no unintended refund requests are created.

**Acceptance Criteria:**
- The user can cancel from the SPM727 screen
- No refund request records are written
- The user is returned to the calling menu
