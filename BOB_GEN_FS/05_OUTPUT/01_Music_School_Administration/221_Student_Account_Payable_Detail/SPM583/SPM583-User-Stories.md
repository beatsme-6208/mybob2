# User Stories -- Student Account Payable Detail

**Program:** SPM583 (Controller: SPM583CL)
**Menu Entry:** S No 221 -- Student Account Payable Detail

---

## US-001 -- Generate Student AP Detail Report

**As a** school finance officer,
**I want to** generate a student accounts payable detail report,
**So that** I can review AP balances by school, status, and date.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter WTRNUM (school), RECSTS (status filter), APDATE (AP date)
- Supports scheduled run via XRUNDT/XRUNTM
- Batch job submitted as 'AP_RPT' using SPM584
- Confirmed via MSGJOBQ with 'Student AP' label
