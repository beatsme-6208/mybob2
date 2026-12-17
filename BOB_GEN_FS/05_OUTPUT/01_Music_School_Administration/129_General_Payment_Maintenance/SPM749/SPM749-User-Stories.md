# SPM749 — General Payment Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who maintain general payment records |
| Supervisor | Higher-authority staff who can create or void protected payment records |

---

### US-001: Create or Maintain a General Payment Record

**As a** School Administrator,
**I want to** create or update a general payment record,
**So that** payment data is accurately recorded in the system.

**Acceptance Criteria:**
- The SPM749 screen allows entry of payment details
- If *IN53 is off (normal record), the user can add, change, or delete
- On confirmation, the payment record is written

---

### US-002: Void a General Payment Record (Higher Authority)

**As a** Supervisor,
**I want to** void a general payment record,
**So that** an erroneous or cancelled payment is marked as voided in the system.

**Acceptance Criteria:**
- Only users with higher authority can void records
- Voided records are marked with higher authority flag (*IN53 on)
- Lower-authority users see voided records in view-only mode

---

### US-003: View an Active Payment Record

**As a** School Administrator,
**I want to** view a payment record that was created or voided by a higher authority,
**So that** I can see the payment details without being able to modify them.

**Acceptance Criteria:**
- If *IN53 is on (higher authority record), the screen is in view-only mode
- No changes can be made to a higher authority record by a lower authority user
- The user can exit the view-only screen without making changes
