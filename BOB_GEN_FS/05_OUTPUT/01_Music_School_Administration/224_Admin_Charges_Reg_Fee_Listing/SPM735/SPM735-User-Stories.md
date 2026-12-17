# User Stories -- Admin Charges / Reg Fee Listing

**Program:** SPM735 (Controller: SPM735CL)
**Menu Entry:** S No 224 -- Admin Charges / Reg Fee Listing

---

## US-001 -- Generate Admin Charges and Registration Fee Listing

**As a** school finance officer,
**I want to** generate a listing of administration charges and registration fees,
**So that** I can verify these charges have been correctly collected.

**Acceptance Criteria:**
- Accessible from menu without SGM580 authentication
- Enter MSTR (master flag) and PGSTS (status filter)
- Supports scheduled run via XRUNDT/XRUNTM
- Report submitted to SPM736JQ; confirmed via MSGJOBQ
- WRKDLC work file managed for concurrent safety
