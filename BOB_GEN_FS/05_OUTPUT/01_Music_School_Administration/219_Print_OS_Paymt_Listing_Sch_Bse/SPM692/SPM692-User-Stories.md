# User Stories -- Print O/S Payment Listing by School/Base

**Program:** SPM692 (Controller: SPM692CL)
**Menu Entry:** S No 219 -- Print O/S Payment Listing by Sch/Bse

---

## US-001 -- Generate O/S Payment Listing by School and Base

**As a** school finance officer,
**I want to** generate an outstanding payment listing grouped by school and course base,
**So that** I can review overdue payments categorised by course base.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter YYMM (year-month) on the parameter screen
- Submitted to SPM693JQ via job queue; confirmed via MSGJOBQ
- Supports scheduled run
