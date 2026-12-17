# SST856 — Print Student With Invalid Mobile List
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who manage student data quality |

---

### US-001: Generate a List of Students with Invalid Mobile Numbers

**As a** School Administrator,
**I want to** generate a report of students with invalid mobile numbers at a specified store,
**So that** I can identify and correct data quality issues.

**Acceptance Criteria:**
- Authority is validated via SGM580
- STR# filters the report to the specified store
- Report lists students whose mobile number fails the validity check
- Output is a printed spool file

---

### US-002: Identify Students Requiring Mobile Number Data Correction

**As a** School Administrator,
**I want to** review the invalid mobile list,
**So that** I can contact students or update their records with valid mobile numbers.

**Acceptance Criteria:**
- Each row on the report shows the student name and their invalid mobile number
- The report is filtered by store (STR#)
- The report provides enough detail to initiate correction
