# User Stories -- O/S Waived Listing

**Program:** SPM943 (Controller: SPM943CL)
**Menu Entry:** S No 233 -- O/S Waived Listing

---

## US-001 -- Generate O/S Waived Listing

**As a** school finance manager,
**I want to** generate a listing of waived outstanding balances,
**So that** I can review and audit all balance waivers granted.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter FRDT/TODT (date range), MSCH (multi-school), MTYPE (item type)
- Submitted to SPM942JQ; confirmed via MSGJOBQ
- Supports scheduled run; both WRKMPY and WRKDLC cleaned up on exit
