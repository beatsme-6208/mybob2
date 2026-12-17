# BNK627 — Cash Deposit Bag Serial No. Enquiry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Cashier/Banking Staff | Staff who review cash deposit bag serial number records |

---

### US-001: Browse Cash Deposit Bag Serial Number Records

**As a** Cashier/Banking Staff member,
**I want to** browse cash deposit bag serial number records in read-only mode,
**So that** I can review which serial numbers have been assigned or used.

**Acceptance Criteria:**
- BNK627 screen loads serial number records into the SCRN2 subfile
- The user can scroll through the subfile to browse records
- No modifications can be made from this screen

---

### US-002: View Details of a Specific Serial Number

**As a** Cashier/Banking Staff member,
**I want to** select a specific serial number from the subfile and view its details,
**So that** I can verify the serial number status and associated bank.

**Acceptance Criteria:**
- The user can select a record from the SCRN2 subfile
- Full details of the selected serial number are displayed
- Details are shown in read-only mode
