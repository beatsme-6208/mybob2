# SST682 — Active Student Information Listing
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who submit and manage active student information reports |
| School Manager | Management staff who review detailed student information |

---

### US-001: Generate Detailed Active Student Information Report

**As a** School Administrator,
**I want to** generate a detailed listing of active students for a specific class or instrument,
**So that** school management has current student contact and enrolment details.

**Acceptance Criteria:**
- Authority is validated via SGM580
- INNBRC filters the report by class or instrument
- The report includes detailed student information (contact details, enrolment data)
- Output is a printed spool file

---

### US-002: Review Student Contact and Enrolment Details

**As a** School Manager,
**I want to** review the active student information listing,
**So that** I can verify contact details and enrolment status are current.

**Acceptance Criteria:**
- The listing shows student name, contact details, and enrolment information
- Students are filtered by the specified class (INNBRC)
- The report is clear and legible for management review
