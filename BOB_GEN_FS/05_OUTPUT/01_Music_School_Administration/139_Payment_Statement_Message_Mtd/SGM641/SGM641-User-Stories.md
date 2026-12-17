# SGM641 — Payment Statement Message Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who maintain message text on payment statements |

---

### US-001: Create or Update the Payment Statement Message

**As a** School Administrator,
**I want to** create or update the message text that appears on printed payment statements,
**So that** students receive relevant and current communications with their statements.

**Acceptance Criteria:**
- The SGM641 screen is accessible with appropriate authority
- PRTCT flag defaults to 'N' (editable); if 'Y' the screen is view-only
- The user can enter or edit the message text
- On confirmation, the message record is written

---

### US-002: Cancel Without Changes

**As a** School Administrator,
**I want to** exit the message maintenance screen without saving changes,
**So that** no unintended message modifications are published to future statements.

**Acceptance Criteria:**
- The user can cancel from the SGM641 screen
- No message record is changed
- The user is returned to the calling menu
