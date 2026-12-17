# ARR768 — Voucher No. Maintenance
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Accounts Receivable Staff | Staff who maintain A/R voucher number records |

---

### US-001: Create or Update an A/R Voucher Number Record

**As an** Accounts Receivable Staff member,
**I want to** create or update an A/R voucher number record,
**So that** voucher numbers are correctly linked to A/R transaction detail records.

**Acceptance Criteria:**
- The ARR768 screen allows entry of voucher number details
- VOCHDR is updated with the new or changed voucher number
- FARDETLLE is updated to link the detail record to the voucher
- Access is controlled via ARRUSR

---

### US-002: Delete an Existing Voucher Number

**As an** Accounts Receivable Staff member,
**I want to** delete a voucher number record,
**So that** stale or erroneous voucher numbers are removed.

**Acceptance Criteria:**
- The user can select an existing voucher for deletion
- Deletion is confirmed before execution
- The VOCHDR record is removed

---

### US-003: Browse and Navigate Voucher Records

**As an** Accounts Receivable Staff member,
**I want to** browse voucher number records,
**So that** I can find and review specific vouchers quickly.

**Acceptance Criteria:**
- The ARR768 screen supports navigation through voucher records
- Records can be filtered or located by voucher number
