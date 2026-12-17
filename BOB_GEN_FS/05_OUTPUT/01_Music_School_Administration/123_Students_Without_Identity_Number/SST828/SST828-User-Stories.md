# SST828 — List of Students Without Identity Number
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff responsible for student data quality |

---

### US-001: Generate a List of Students Without an Identity Number

**As a** School Administrator,
**I want to** generate a report of students who have no identity number recorded at a specified store,
**So that** I can identify gaps in student identity data.

**Acceptance Criteria:**
- Authority is validated via SGM580
- STR# filters the report to the specified store
- Report lists students where the identity number field is blank or missing
- Output is a printed spool file

---

### US-002: Identify and Correct Missing Identity Number Records

**As a** School Administrator,
**I want to** review the report of students without identity numbers,
**So that** I can update missing records to ensure compliance and data completeness.

**Acceptance Criteria:**
- Each row on the report shows the student name and their current (missing) identity number
- The report is filtered by store (STR#)
- The report is actionable for data correction
