# User Stories: Approve Course Product IU

**Module:** Approve Course Product IU
**Primary Program:** SGM676 (CL: SGM676CL)
**Menu Option S No:** 45

---

## US-SGM676-001: Approve Selected Course IU Records

**As a** School user with approval authority,
**I want to** select one or more Course IU records and confirm approval,
**So that** approved IUs can proceed to student IU batch generation.

**Acceptance Criteria:**
- The user can enter X next to individual IU rows to mark them for approval.
- Pressing Cmd 07 (Accept) updates the status of selected IUs to Approved.
- The approval date, time, and user identity are recorded on each approved record.

---

## US-SGM676-002: Select All IU Records for Approval

**As a** School user,
**I want to** press Cmd 02 to select all displayed IU records at once,
**So that** I can approve all without having to mark each one individually.

**Acceptance Criteria:**
- Pressing Cmd 02 marks all subfile rows for approval.
- Subsequent Cmd 07 approves all selected records.

---

## US-SGM676-003: Position List by IU Number

**As a** School user,
**I want to** enter a Course IU Number to position the displayed list,
**So that** I can quickly navigate to a specific IU for approval.

**Acceptance Criteria:**
- Entering a Course IU Number in the "Start at Course IU#" field repositions the list at or near that IU.

---

## US-SGM676-004: View IU Detail Before Approving

**As a** School user,
**I want to** enter I next to an IU record to review its full details before approving,
**So that** I can verify the content is correct.

**Acceptance Criteria:**
- Entering I on an IU row opens the full IU detail view.
- After viewing, the user is returned to the approval list.

---

## US-SGM676-005: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this approval screen,
**So that** IU approval is restricted to authorised personnel.

**Acceptance Criteria:**
- Unauthorised users (not SCH or below level 1) are denied access and the session ends.
