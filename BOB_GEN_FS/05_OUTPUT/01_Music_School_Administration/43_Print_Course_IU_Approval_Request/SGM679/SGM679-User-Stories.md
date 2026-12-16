# User Stories: Print Course IU Approval Request

**Module:** Print Course IU Approval Request
**Primary Program:** SGM679 (CL: SGM679CL)
**Menu Option S No:** 43

---

## US-SGM679-001: Select and Print IU Approval Requests

**As a** School user,
**I want to** select one or more Course IU records and submit a batch print job for the Approval Request document,
**So that** the printed form can be distributed for authorisation.

**Acceptance Criteria:**
- The user can enter X next to individual IU rows to mark them for printing.
- Pressing Cmd 07 submits a background print job for all selected IUs.
- A confirmation message is displayed after successful job submission.

---

## US-SGM679-002: Select All IU Records at Once

**As a** School user,
**I want to** press Cmd 02 to select all displayed IU records in one step,
**So that** I can quickly include all IUs without selecting them individually.

**Acceptance Criteria:**
- Pressing Cmd 02 marks all subfile rows as selected.
- Subsequent press of Cmd 07 submits the print job for all selected IUs.

---

## US-SGM679-003: Position List by Course Unit

**As a** School user,
**I want to** type a Course Unit code in the "Start at Course Unit" field to position the displayed list,
**So that** I can quickly navigate to relevant IU records for a specific course.

**Acceptance Criteria:**
- Entering a Course Unit code positions the subfile at the matching or nearest record.
- The list updates to reflect the starting position.

---

## US-SGM679-004: View IU Detail Before Printing

**As a** School user,
**I want to** enter I next to an IU row to view its full detail including SKU items,
**So that** I can verify the contents before including it in the print job.

**Acceptance Criteria:**
- Entering I next to an IU row opens the Course IU Detail Enquiry screen (via SGM675).
- After viewing, the user is returned to the selection screen.

---

## US-SGM679-005: Exit Without Printing

**As a** School user,
**I want to** press Cmd 01 to exit the selection screen without submitting a print job,
**So that** I can cancel the operation if I change my mind.

**Acceptance Criteria:**
- Pressing Cmd 01 exits the screen without submitting a print job.
- Any temporary work data created for the session is cleaned up automatically.
