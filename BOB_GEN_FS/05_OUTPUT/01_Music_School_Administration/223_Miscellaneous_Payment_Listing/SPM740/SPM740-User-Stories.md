# User Stories -- Miscellaneous Payment Listing

**Program:** SPM740 (Controller: SPM740CL)
**Menu Entry:** S No 223 -- Miscellaneous Payment Listing

---

## US-001 -- Generate Miscellaneous Payment Listing

**As a** school finance officer,
**I want to** generate a listing of miscellaneous charge payments for a date range,
**So that** I can review ad hoc charge collections.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter SNO (school), FRDAT1/TODAT1 (date range), MISCNO (misc charge code)
- Report submitted to SPM741 immediately (no schedule option)
- Confirmed via MSGJOBQ
