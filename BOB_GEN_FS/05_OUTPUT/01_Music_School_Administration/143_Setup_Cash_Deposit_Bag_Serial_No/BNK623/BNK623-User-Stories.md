# BNK623 — Setup Cash Deposit Bag Serial No.
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Cashier/Banking Staff | Staff who set up cash deposit bag serial numbers |

---

### US-001: Set Up Initial Cash Deposit Bag Serial Numbers for a Bank

**As a** Cashier/Banking Staff member,
**I want to** set up the initial cash deposit bag serial numbers for a specific bank,
**So that** deposit bags have unique identifying serial numbers for tracking and reconciliation.

**Acceptance Criteria:**
- Dedicated banking authority is validated before the setup screen is shown
- BNK623 screen allows entry of bank code and serial number range
- On confirmation, serial number records are written for the bank
- Serial numbers are immediately available for use

---

### US-002: Cancel the Setup Without Changes

**As a** Cashier/Banking Staff member,
**I want to** exit the setup screen without committing,
**So that** no unintended serial number records are created.

**Acceptance Criteria:**
- The user can cancel from the BNK623 screen
- No serial number records are written
- The user is returned to the calling menu
