# BNK624 (mode U) — Change Cash Deposit Bag Serial No.
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Cashier/Banking Staff | Staff who maintain cash deposit bag serial numbers |

---

### US-001: Change an Existing Cash Deposit Bag Serial Number

**As a** Cashier/Banking Staff member,
**I want to** change an existing cash deposit bag serial number,
**So that** the records reflect the correct serial number after a change in deposit bags.

**Acceptance Criteria:**
- BNK624CL is called with TYPE='U' for change mode
- Dedicated banking authority is validated
- The screen shows the existing serial number and allows entry of the new number
- On confirmation, the serial number record is updated

---

### US-002: Cancel the Change Without Modifications

**As a** Cashier/Banking Staff member,
**I want to** exit the change screen without committing,
**So that** no unintended serial number changes occur.

**Acceptance Criteria:**
- The user can cancel from the BNK624 screen
- No serial number records are changed
- The user is returned to the calling menu
