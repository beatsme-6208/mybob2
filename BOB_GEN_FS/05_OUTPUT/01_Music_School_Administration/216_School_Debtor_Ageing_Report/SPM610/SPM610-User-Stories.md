# User Stories -- School Debtor Ageing Report

**Program:** SPM610 (Controller: SPM610CL)
**Menu Entry:** S No 216 -- School Debtor Ageing Report

---

## US-001 -- Generate School Debtor Ageing Report

**As a** school finance officer,
**I want to** generate a debtor ageing report for a specific year-month,
**So that** I can review outstanding balances aged by time period.

**Acceptance Criteria:**
- Must be authenticated via SGM580 (SCH group, level 1+)
- Enter YYMM (year-month) on the parameter screen
- Report submitted to batch job queue (MENU16 option 8228)
- Supports scheduled run via XRUNDT/XRUNTM
- Job confirmed via MSGJOBQ
