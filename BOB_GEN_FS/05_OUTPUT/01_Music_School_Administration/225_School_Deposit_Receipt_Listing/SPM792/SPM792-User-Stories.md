# User Stories -- School Deposit Receipt Listing

**Program:** SPM792 (Controller: SPM792CL)
**Menu Entry:** S No 225 -- School Deposit Receipt Listing

---

## US-001 -- Generate School Deposit Receipt Listing

**As a** school finance officer,
**I want to** generate a listing of deposit receipts as at a specific date,
**So that** I can verify deposits collected and receipted.

**Acceptance Criteria:**
- Accessible from menu without authentication
- Enter ASDT (as-at date), REP1/REP2 (format), MTRNUM (school scope)
- MTRNUM='N' = all schools; 'Y' = multi-school selection
- Submitted to SPM793JQ; confirmed via MSGJOBQ
- Supports scheduled run
