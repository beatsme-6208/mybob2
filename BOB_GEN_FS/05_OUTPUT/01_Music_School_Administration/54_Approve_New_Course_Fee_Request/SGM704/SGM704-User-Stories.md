# User Stories: Approve New Course Fee Request

**Module:** Approve New Course Fee Request
**Primary Program:** SGM704 (no CL — direct call)
**Menu Option S No:** 54

---

## US-SGM704-001: Filter Fee Requests by Course and Date

**As an** authorised user,
**I want to** enter a course code and optional fee start date on the filter screen,
**So that** I can focus the approval list on the specific course fees I need to review.

**Acceptance Criteria:**
- The filter screen accepts a course code and optional start date.
- Pressing Cmd 07 loads the approval subfile filtered to matching records.

---

## US-SGM704-002: Search for a Course Code

**As an** authorised user,
**I want to** press Cmd 03 on the filter screen to search for a course code,
**So that** I can find the correct course without knowing its code.

**Acceptance Criteria:**
- Pressing Cmd 03 opens a course code search screen.
- Selecting a course populates the course code field.

---

## US-SGM704-003: Mark Fee Requests for Approval

**As an** authorised user,
**I want to** enter A next to fee request rows in the approval list,
**So that** I can select the specific records I want to approve.

**Acceptance Criteria:**
- Entering A marks a row for approval.
- Multiple rows can be marked in a single pass.
- Already-processed rows are displayed in blue and cannot be selected.

---

## US-SGM704-004: View Fee Request Details Before Approving

**As an** authorised user,
**I want to** enter I next to a fee request to view its full details,
**So that** I can verify all fee components before approving.

**Acceptance Criteria:**
- Entering I opens the detail view showing all fee components and audit information.
- After viewing, the user is returned to the approval list.

---

## US-SGM704-005: Confirm Approval

**As an** authorised user,
**I want to** press Cmd 08 to approve all A-marked fee requests at once,
**So that** the approved fees become effective and the records are marked accordingly.

**Acceptance Criteria:**
- Pressing Cmd 08 updates all A-marked fee request records to Approved status.
- Cmd 08 is only visible and active when the subfile contains records.
