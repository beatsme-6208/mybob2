# SPM671 — School AP Enquiry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff who review school Accounts Payable records |
| Calling Program | Other programs that invoke the AP enquiry with specific student/type context |

---

### US-001: View School Accounts Payable Records in Read-Only Mode

**As a** School Administrator,
**I want to** view school AP records in read-only mode,
**So that** I can review AP obligations without risk of accidental changes.

**Acceptance Criteria:**
- The SPM671 screen displays school AP records
- No data modifications can be made from the enquiry
- The user can browse and navigate AP records

---

### US-002: Invoke the AP Enquiry With Student and Type Context

**As a** Calling Program,
**I want to** pass STUDN and TYPE parameters to SPM671CL,
**So that** the enquiry opens pre-filtered to the relevant student and AP type.

**Acceptance Criteria:**
- SPM671CL accepts STUDN and TYPE parameters (added 19/02/2003 by TAYLH)
- The screen pre-selects the student identified by STUDN
- The enquiry type is controlled by the TYPE parameter
- The calling program can invoke SPM671 as a sub-enquiry
