# User Stories -- Terminated Student O/S Adj Listing

**Program:** SPM817 (Controller: SPM817CL)
**Menu Entry:** S No 232 -- Terminated Student O/S Adj Listing

---

## US-001 -- Generate Terminated Student O/S Adjustment Listing

**As a** school finance officer,
**I want to** generate a listing of outstanding adjustments for terminated students,
**So that** I can clear and reconcile balances for students who have left.

**Acceptance Criteria:**
- Accessible from menu without authentication
- Enter FRDT/TODT (date range)
- Submitted to SPM818JQ; confirmed via MSGJOBQ
- Supports scheduled run; work files cleaned up on exit
