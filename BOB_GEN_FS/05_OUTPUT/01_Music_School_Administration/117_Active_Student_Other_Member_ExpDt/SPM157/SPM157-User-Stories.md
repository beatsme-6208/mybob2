# SPM157 — Active Student Other Member Expiry Date List
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who submit and manage member expiry reports |
| School Manager | Management staff who act on expiring memberships |

---

### US-001: List Active Students with Approaching or Expired Other Member Dates

**As a** School Administrator,
**I want to** generate a report of active students whose Other Member membership is expiring or has expired,
**So that** the school can proactively contact students for membership renewal.

**Acceptance Criteria:**
- Authority is validated via SGM580
- MBR1 work file is allocated before SPM157 is called
- SPM157 screen allows confirmation of report parameters
- Batch report is submitted on confirmation
- Report lists active students with expiry dates

---

### US-002: Review and Act on Expiring Memberships

**As a** School Manager,
**I want to** review the expiry date report,
**So that** I can prioritise outreach to students whose Other Member benefits are lapsing.

**Acceptance Criteria:**
- Report clearly shows student name and Other Member expiry date
- Students are sorted or grouped by expiry date proximity
- The report is printed as a spool file
