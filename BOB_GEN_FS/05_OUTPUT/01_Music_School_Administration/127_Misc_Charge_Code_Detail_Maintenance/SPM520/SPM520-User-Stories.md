# SPM520 — Misc. Charge Code Detail Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to maintain miscellaneous charge code details |

---

### US-001: Create or Update a Miscellaneous Charge Code Detail Record

**As a** School Administrator,
**I want to** create or update a detail record for a miscellaneous charge code,
**So that** the full charge code configuration is complete and usable in billing.

**Acceptance Criteria:**
- Authority is validated via SGM580
- The SPM520 screen requires a valid header code (from SPM504)
- Detail record fields are entered and confirmed
- On confirmation, the detail record is written

---

### US-002: Delete an Existing Charge Code Detail

**As a** School Administrator,
**I want to** delete a charge code detail record that is no longer needed,
**So that** the charge code configuration remains accurate.

**Acceptance Criteria:**
- The user can select an existing detail for deletion
- Deletion is confirmed before execution
- The detail record is removed from the charge code

---

### US-003: Cancel and Exit Without Changes

**As a** School Administrator,
**I want to** exit the maintenance screen without saving changes,
**So that** no unintended modifications are made.

**Acceptance Criteria:**
- The user can cancel from the SPM520 screen
- No records are written
- The user is returned to the calling menu
