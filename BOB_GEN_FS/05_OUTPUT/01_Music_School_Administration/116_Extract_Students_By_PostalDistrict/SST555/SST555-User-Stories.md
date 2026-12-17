# SST555 — Extract Students Records By Postal District
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Manager | Management staff who use postal district extracts for campaigns and analysis |

---

### US-001: Extract Student Records Grouped by Postal District

**As a** School Manager,
**I want to** extract student records grouped by postal district,
**So that** I can target mailing campaigns or analyse student geographic distribution.

**Acceptance Criteria:**
- Authority is validated via SGM580
- SST555JQ is submitted to the job queue with the required parameters
- Output groups students by postal district
- The report includes student names and postal district codes

---

### US-002: Filter Extraction by Date Month

**As a** School Manager,
**I want to** filter the student extract by a specific month,
**So that** I can focus the analysis on students enrolled or active during a particular month.

**Acceptance Criteria:**
- The date month parameter (added 08/08/2012) is passed to SST555JQ
- Only students matching the specified month criterion are included
- The report header shows the month filter applied
