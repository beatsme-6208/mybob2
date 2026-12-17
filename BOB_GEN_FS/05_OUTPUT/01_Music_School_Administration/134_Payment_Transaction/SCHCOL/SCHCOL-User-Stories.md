# SCHCOL — Payment Transaction
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Cashier | Staff who collect and process student payments |

---

### US-001: Record a Payment Transaction from a Student

**As a** School Cashier,
**I want to** enter and record a payment transaction from a student,
**So that** the student's account is updated with the received payment.

**Acceptance Criteria:**
- The SCHCOL screen allows entry of payment amount, tender type, and student reference
- Multiple tender types are supported
- On confirmation, the payment transaction is recorded against the student's account
- The student's outstanding balance is updated

---

### US-002: Process GST Audit for School Other Income

**As a** School Cashier,
**I want to** ensure GST audit records are created for school other income payments,
**So that** financial compliance reporting is accurate.

**Acceptance Criteria:**
- On payment confirmation, SPM577CL is called for GST audit creation (as modified 02/12/2008)
- GST audit records are created for applicable income types
- The process is transparent to the cashier

---

### US-003: Cancel a Payment Transaction in Progress

**As a** School Cashier,
**I want to** cancel a payment transaction before it is committed,
**So that** no erroneous transactions are recorded.

**Acceptance Criteria:**
- The user can cancel from the SCHCOL screen before confirmation
- No payment record is written
- No GST audit record is created
- The student's balance is unchanged
