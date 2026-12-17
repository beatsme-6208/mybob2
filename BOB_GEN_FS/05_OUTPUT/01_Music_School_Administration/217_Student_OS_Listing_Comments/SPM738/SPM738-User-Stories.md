# User Stories -- Student O/S Listing (Comments)

**Program:** SPM738 (Controller: SPM738CL)
**Menu Entry:** S No 217 -- Student O/S Listing (Comments)

---

## US-001 -- Generate Student Outstanding Listing With Comments

**As a** school finance officer,
**I want to** generate a student outstanding payment listing with comments for a period,
**So that** I can review overdue accounts along with any notes recorded.

**Acceptance Criteria:**
- SGM580 auth required (SCH group, level 1+)
- Enter PDMY (period date), PMTH (month), STR# (school filter)
- Supports scheduled run via XRUNDT/XRUNTM
- Report submitted to SPM747JQ; confirmed via MSGJOBQ
