# SST834 — Student Contact Purification List
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff responsible for student data quality |
| School Manager | Management staff who review data quality findings |

---

### US-001: Generate a Contact Data Quality Report

**As a** School Administrator,
**I want to** generate a contact purification report for student records,
**So that** I can identify contact records that need correction or removal.

**Acceptance Criteria:**
- Authority is validated via SGM580
- Report identifies student contact records with quality issues
- Output is a printed spool file

---

### US-002: Review Contact Purification Findings

**As a** School Manager,
**I want to** review the contact purification findings,
**So that** I can prioritise data quality improvement actions.

**Acceptance Criteria:**
- Report clearly identifies which student contacts require purification
- Each issue type (duplicate, invalid format, missing data) is distinguishable
- The report is actionable for data correction
