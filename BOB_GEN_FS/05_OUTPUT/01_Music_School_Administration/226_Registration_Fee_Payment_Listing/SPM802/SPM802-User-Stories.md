# User Stories -- Registration Fee Payment Listing

**Program:** SPM802 (Controller: SPM802CL)
**Menu Entry:** S No 226 -- Registration Fee Payment Listing

---

## US-001 -- Generate Registration Fee Payment Listing

**As a** school finance officer,
**I want to** generate a listing of registration fee payments for a year-month,
**So that** I can reconcile registration fees collected.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter YYMM (year-month) on the parameter screen
- Submitted to SPM803JQ; confirmed via MSGJOBQ
- Supports scheduled run
