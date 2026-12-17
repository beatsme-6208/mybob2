# User Stories -- Late Course Income Creation Listing

**Program:** SPM821 (Controller: SPM821CL)
**Menu Entry:** S No 231 -- Late Crse Income Creation Listing

---

## US-001 -- Generate Late Course Income Creation Listing

**As a** school finance officer,
**I want to** generate a listing of course income records created late,
**So that** I can identify and review income created after the normal generation deadline.

**Acceptance Criteria:**
- Accessible from menu without authentication
- Enter FRDT/TODT (date range) and IYM (income year-month)
- Submitted to SPM822JQ; confirmed via MSGJOBQ
- Supports scheduled run; work files cleaned up on exit
