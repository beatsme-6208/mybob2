# SGM608 — Administration Charge Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to maintain administration charges |

---

### US-001: Create or Update an Administration Charge Record

**As a** School Administrator,
**I want to** create or update an administration charge record,
**So that** correct charges are applied to student accounts.

**Acceptance Criteria:**
- Authority is validated via SGM580
- CMD parameter drives the mode (add/change)
- The SGM608 screen allows entry of charge details
- On confirmation, the record is written

---

### US-002: Delete an Existing Administration Charge

**As a** School Administrator,
**I want to** delete an administration charge record,
**So that** obsolete charges are removed from the system.

**Acceptance Criteria:**
- CMD mode set to delete
- Deletion confirmed before execution
- The charge record is removed

---

### US-003: Cancel and Exit Without Changes

**As a** School Administrator,
**I want to** exit the charge maintenance screen without changes,
**So that** no unintended records are modified.

**Acceptance Criteria:**
- Cancel exits without writing changes
- User returned to calling menu
