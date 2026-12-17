# User Stories -- Administration Fee Payment Listing

**Program:** SPM804 (Controller: SPM804CL)
**Menu Entry:** S No 227 -- Administration Fee Payment Listing

---

## US-001 -- Generate Administration Fee Payment Listing

**As a** school finance officer,
**I want to** generate a listing of administration fee payments for a year-month,
**So that** I can reconcile administration fees collected.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter YYMM (year-month)
- Submitted to SPM805JQ; confirmed via MSGJOBQ
- Supports scheduled run
