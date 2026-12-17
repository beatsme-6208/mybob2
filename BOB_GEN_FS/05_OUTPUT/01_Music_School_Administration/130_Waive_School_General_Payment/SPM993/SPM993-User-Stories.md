# SPM993 — Waive School General Payment
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with authority to waive school general payments |

---

### US-001: Waive an Existing School General Payment

**As a** School Administrator,
**I want to** waive an outstanding school general payment,
**So that** the payment obligation is removed from the student's or school's account.

**Acceptance Criteria:**
- Authority is validated via SGM580
- The SPM993 screen displays the payment to be waived
- The user reviews the payment details before confirming
- On confirmation, the payment is marked as waived
- The user receives confirmation of the waiver

---

### US-002: Cancel the Waiver Without Changes

**As a** School Administrator,
**I want to** exit the waiver screen without committing,
**So that** no unintended waivers are applied.

**Acceptance Criteria:**
- The user can cancel from the SPM993 screen
- No waiver is applied to the payment
- The user is returned to the calling menu
