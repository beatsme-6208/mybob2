# SPM504 — Misc. Charge Code Header Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to maintain miscellaneous charge code headers |

---

### US-001: Create or Update a Miscellaneous Charge Code Header

**As a** School Administrator,
**I want to** create or update a miscellaneous charge code header record,
**So that** new charge codes are available for use in billing and payment processing.

**Acceptance Criteria:**
- Authority is validated via SGM580 with school-level minimum level 1
- The SPM504 screen allows entry of charge code header details
- On confirmation, the header record is written
- The header is immediately available for detail records in SPM520

---

### US-002: Delete an Existing Charge Code Header

**As a** School Administrator,
**I want to** delete a charge code header that is no longer needed,
**So that** the charge code list remains clean and up-to-date.

**Acceptance Criteria:**
- The user can select an existing header for deletion
- Deletion is confirmed before execution
- The header and its associated details are removed

---

### US-003: Cancel and Exit Without Changes

**As a** School Administrator,
**I want to** exit the maintenance screen without saving changes,
**So that** no unintended modifications are made.

**Acceptance Criteria:**
- The user can cancel from the SPM504 screen
- No records are written
- The user is returned to the calling menu
