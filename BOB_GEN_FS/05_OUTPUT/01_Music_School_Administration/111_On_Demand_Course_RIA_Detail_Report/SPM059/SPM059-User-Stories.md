# SPM059 — On Demand Course RIA Detail Report
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Manager | Management staff who review revenue impact of On Demand course cancellations |

---

### US-001: Generate an RIA Detail Report for On Demand Courses

**As a** School Manager,
**I want to** run the On Demand Course RIA Detail Report for a specific cancellation code,
**So that** I can understand the revenue impact of course cancellations.

**Acceptance Criteria:**
- The batch job is submitted with CANCOD, MTRNUM, MBR1, run date/time, scheduled date/time, and assessment date parameters
- The report is generated and written to the work file member (MBR1)
- The report details each cancellation's revenue impact
- The report includes run date/time and scheduled date/time in its header

---

### US-002: Review Cancellation Impact on Course Revenue

**As a** School Manager,
**I want to** review the detail rows of the RIA report,
**So that** I can identify which course cancellations had the greatest revenue impact.

**Acceptance Criteria:**
- Each row in the report corresponds to a specific On Demand course cancellation
- Revenue impact is calculated and shown per cancellation
- The report is filtered by the CANCOD and MTRNUM parameters provided
- The report can be printed or viewed as a spool file
