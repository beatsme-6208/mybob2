# SGM693 — Payment Due Date SMS Send Date Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to configure payment SMS reminders |

---

### US-001: Set or Update the SMS Send Date for Payment Due Reminders

**As a** School Administrator,
**I want to** set or update the date when SMS reminders are sent for upcoming payment due dates,
**So that** students receive timely reminders before their payments fall due.

**Acceptance Criteria:**
- Authority is validated via SGM580
- CMD parameter controls the operation mode
- The SGM693 screen shows the current SMS send date configuration
- The user can modify the date and confirm
- On confirmation, the SMS send date record is updated

---

### US-002: Cancel Without Changes

**As a** School Administrator,
**I want to** exit the SMS send date maintenance screen without committing changes,
**So that** no unintended configuration changes affect the SMS reminder schedule.

**Acceptance Criteria:**
- The user can cancel from the SGM693 screen
- No SMS send date record is changed
- The user is returned to the calling menu
