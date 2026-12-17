# User Stories -- O/S Course Income Adj Listing

**Program:** SPM819 (Controller: SPM819CL)
**Menu Entry:** S No 230 -- O/S Course Income Adj Listing

---

## US-001 -- Generate O/S Course Income Adjustment Listing

**As a** school finance officer,
**I want to** generate a listing of outstanding course income adjustments,
**So that** I can review income variances and corrections.

**Acceptance Criteria:**
- Accessible from menu without authentication
- Enter FRDT/TODT (date range) and IYM (income year-month)
- Supports course code selection (added Nov 2004)
- Submitted to SPM820JQ; confirmed via MSGJOBQ
- Both WRKDLC and WRKDPT managed; cleaned up on exit
