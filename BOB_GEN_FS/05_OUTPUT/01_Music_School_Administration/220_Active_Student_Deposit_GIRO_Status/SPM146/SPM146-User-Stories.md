# User Stories -- Active Student Deposit/GIRO Status

**Program:** SPM146 (Controller: SPM146CL)
**Menu Entry:** S No 220 -- Active Student Deposit/GIRO Status

---

## US-001 -- Generate Active Student Deposit/GIRO Status Report

**As a** school finance manager,
**I want to** generate a report of active students showing their deposit and GIRO payment status,
**So that** I can identify students not on GIRO and those with insufficient deposits.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Select MTRNUM: 'N'=all schools or 'Y'=multi-school selection
- Work file WRKDLC created with unique member for concurrent safety
- Report submitted to SPM147JQ; confirmed via MSGJOBQ
- Work file cleaned up on cancel or completion
