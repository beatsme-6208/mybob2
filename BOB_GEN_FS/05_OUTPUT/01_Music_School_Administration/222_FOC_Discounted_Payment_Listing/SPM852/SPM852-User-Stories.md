# User Stories -- FOC/Discounted Payment Listing

**Program:** SPM852 (Controller: SPM852CL)
**Menu Entry:** S No 222 -- FOC/Discounted Payment Listing

---

## US-001 -- Generate FOC/Discounted Payment Listing

**As a** school administrator,
**I want to** generate a listing of all FOC or discounted payments for a date range,
**So that** I can review concession payments and verify discount code usage.

**Acceptance Criteria:**
- Accessible from menu without SGM580 authentication
- Enter FRYM/TOYM (from/to year-month), FOCDS (type), CDE (discount code)
- Uses MENU16 option 9322 for job queue (different from standard 8228)
- Report submitted to SPM853JQ; confirmed via MSGJOBQ
- Both WRKDLC and WRKDPT work files managed; cleaned up on cancel/exit
