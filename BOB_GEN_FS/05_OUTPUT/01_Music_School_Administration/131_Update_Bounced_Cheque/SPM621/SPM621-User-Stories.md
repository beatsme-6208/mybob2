# SPM621 — Update Bounced Cheque
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Cashier | Staff who process cheque payments and handle bounced cheques |

---

### US-001: Record a Cheque Payment as Bounced

**As a** School Cashier,
**I want to** mark a cheque payment as bounced in the system,
**So that** the student's account reflects the reversed payment.

**Acceptance Criteria:**
- The SPM621 screen allows entry of bounced cheque details
- The cheque reference is validated against an existing payment
- The user can review the bounced cheque details before confirming

---

### US-002: Confirm and Submit Bounced Cheque Processing

**As a** School Cashier,
**I want to** confirm the bounced cheque and trigger batch processing,
**So that** the payment reversal and outstanding balance updates are processed automatically.

**Acceptance Criteria:**
- On confirmation, a batch job is submitted using RUNQ/CTLQS job queue variables
- The batch job processes the bounce consequences (reversal, balance update, notifications)
- The user is informed of successful submission

---

### US-003: Cancel Without Making Changes

**As a** School Cashier,
**I want to** exit the bounced cheque screen without committing changes,
**So that** no unintended reversals are processed.

**Acceptance Criteria:**
- The user can cancel from the SPM621 screen
- No batch job is submitted
- No payment records are changed
- The user is returned to the calling menu
