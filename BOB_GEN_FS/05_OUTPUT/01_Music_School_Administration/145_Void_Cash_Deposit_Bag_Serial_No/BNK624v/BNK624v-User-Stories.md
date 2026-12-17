# BNK624 (mode V) — Void Cash Deposit Bag Serial No.
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Cashier/Banking Staff | Staff who void cash deposit bag serial numbers |

---

### US-001: Void an Existing Cash Deposit Bag Serial Number

**As a** Cashier/Banking Staff member,
**I want to** void an existing cash deposit bag serial number,
**So that** decommissioned or erroneous deposit bags are marked as void in the system.

**Acceptance Criteria:**
- BNK624CL is called with TYPE='V' for void mode
- Dedicated banking authority is validated
- The screen shows the existing serial number for void confirmation
- On confirmation, the serial number record is marked as void

---

### US-002: Cancel the Void Without Changes

**As a** Cashier/Banking Staff member,
**I want to** exit the void screen without committing,
**So that** no unintended serial number voids occur.

**Acceptance Criteria:**
- The user can cancel from the BNK624 screen
- No serial number records are voided
- The user is returned to the calling menu
