# ARR893 — Change Tender Type
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Cashier | Staff who manage payment tender types |

---

### US-001: Change the Tender Type of an Existing Payment Transaction

**As a** School Cashier,
**I want to** change the tender type of an existing payment transaction,
**So that** the payment record reflects the correct payment method.

**Acceptance Criteria:**
- The ARR893 screen allows selection of the new tender type
- The original tender type record is updated
- If the drawer is 'C' (Closed), additional bank deposit records are created

---

### US-002: Process Associated Bank Deposit Updates When Drawer is Closed

**As a** School Cashier,
**I want to** ensure bank deposit records are updated when the drawer is closed after a tender type change,
**So that** bank reconciliation reflects the correct tender breakdown.

**Acceptance Criteria:**
- If drawer status is 'C', a new BNKDPH record is created
- If drawer status is 'C', a new BNKDPD record is created
- Original tender type record is updated regardless of drawer status
- Changes are confirmed before writing
