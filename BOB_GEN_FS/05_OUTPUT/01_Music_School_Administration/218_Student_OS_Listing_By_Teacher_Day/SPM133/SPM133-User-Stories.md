# User Stories -- Student O/S Listing By Teacher/Day

**Program:** SPM133 (Controller: SPM133CL)
**Menu Entry:** S No 218 -- Student O/S Listing By Teacher/Day

---

## US-001 -- Generate Student Outstanding Listing By Teacher/Day

**As a** school finance officer,
**I want to** generate a student outstanding listing grouped by teacher or day,
**So that** I can identify which teachers have students with overdue payments.

**Acceptance Criteria:**
- SGM580 auth required (SCH, level 1+)
- Enter YYMM, STR# (school), CHOICE (teacher/day grouping)
- 2023 update: CHOICE also supports course code grouping
- Unique work file member prevents conflicts with concurrent users
- Report submitted to SPM134JQ; confirmed via MSGJOBQ
- Work file cleaned up on cancel or completion
