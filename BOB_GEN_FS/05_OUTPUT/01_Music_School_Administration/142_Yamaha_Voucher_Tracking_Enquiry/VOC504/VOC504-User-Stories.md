# VOC504 — Yamaha Voucher Tracking Enquiry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| Sales/Admin Staff | Staff who track and review Yamaha voucher issuance |

---

### US-001: Browse Yamaha Voucher Header Records by Store and Date

**As a** Sales/Admin Staff member,
**I want to** browse Yamaha voucher header records filtered by store and date,
**So that** I can track vouchers issued for a specific store and period.

**Acceptance Criteria:**
- VOC504 screen loads voucher headers from VOCHDRL2 keyed by store and date
- The subfile displays multiple voucher headers for browsing
- Store information is displayed from TBLSTR
- The enquiry is read-only; no data can be modified

---

### US-002: View Voucher Detail Records Linked to a Selected Header

**As a** Sales/Admin Staff member,
**I want to** view the details of a specific voucher,
**So that** I can verify the voucher issuance details and amount.

**Acceptance Criteria:**
- The user can select a voucher header from the subfile
- VOCDTL detail records are displayed for the selected voucher
- Detail information is shown in read-only mode
