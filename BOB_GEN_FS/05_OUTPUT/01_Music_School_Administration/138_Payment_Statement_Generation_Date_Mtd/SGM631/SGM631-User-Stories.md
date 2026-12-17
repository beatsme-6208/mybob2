# SGM631 — Payment Statement Generation Date Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to configure payment statement generation |

---

### US-001: Set or Update the Payment Statement Generation Date

**As a** School Administrator,
**I want to** set or update the date on which payment statements are automatically generated,
**So that** students receive their payment statements on the correct cycle date.

**Acceptance Criteria:**
- Authority is validated via SGM580
- CMD parameter controls the operation mode
- The SGM631 screen shows the current generation date
- The user can modify the date and confirm
- On confirmation, the generation date record is updated

---

### US-002: Cancel Without Changes

**As a** School Administrator,
**I want to** exit the generation date maintenance screen without committing changes,
**So that** no unintended configuration changes occur.

**Acceptance Criteria:**
- The user can cancel from the SGM631 screen
- No generation date record is changed
- The user is returned to the calling menu
