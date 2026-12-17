# VOC502 — Yamaha Voucher Issue Entry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Sales/Admin Staff | Staff who issue Yamaha vouchers against POS transactions |

---

### US-001: Issue a Yamaha Voucher Against a POS Transaction

**As a** Sales/Admin Staff member,
**I want to** issue a Yamaha voucher against an eligible POS transaction,
**So that** the customer receives a voucher for their purchase.

**Acceptance Criteria:**
- MENUCTL provides menu-level access control
- VOC502 screen displays POS transactions from POSHDRL1 for selection
- The user selects a POS transaction and confirms the voucher issue
- On confirmation, a VOCHDR record is created for the issued voucher
- The FARDETLLE A/R detail record is updated

---

### US-002: Browse and Navigate POS Header Records to Select a Transaction

**As a** Sales/Admin Staff member,
**I want to** browse POS header records to find the correct transaction for voucher issuance,
**So that** I can ensure the voucher is issued against the right transaction.

**Acceptance Criteria:**
- POSHDRL1 provides a navigable list of POS transaction headers
- The user can search or scroll to locate the correct transaction
- Selected transaction details are shown before voucher issuance is confirmed
