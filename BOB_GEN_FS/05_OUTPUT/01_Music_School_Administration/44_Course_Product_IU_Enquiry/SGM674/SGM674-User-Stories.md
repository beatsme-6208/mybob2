# User Stories: Course Product IU Enquiry

**Module:** Course Product IU Enquiry
**Primary Program:** SGM674 (CL: SGM674CL)
**Menu Option S No:** 44

---

## US-SGM674-001: Browse Course IU Records

**As a** School user,
**I want to** view a list of Course IU records,
**So that** I can find information about existing IU definitions without making changes.

**Acceptance Criteria:**
- A scrollable list of IU records is displayed with IU number, course unit, description, expense code, store, dates, and status.
- The user can scroll through pages using Roll keys.

---

## US-SGM674-002: Position List by Course Unit

**As a** School user,
**I want to** enter a Course Unit code to position the displayed list,
**So that** I can quickly navigate to IU records for a specific course.

**Acceptance Criteria:**
- Entering a Course Unit code in the "Start at Course Unit" field repositions the list at the matching or nearest record.

---

## US-SGM674-003: Filter by IU Status

**As a** School user,
**I want to** enter a status code to filter the IU list,
**So that** I can focus on IUs at a specific stage (e.g. pending, approved).

**Acceptance Criteria:**
- Entering a valid status code filters the subfile to show only IUs with that status.
- Leaving the status field blank shows all IU records regardless of status.

---

## US-SGM674-004: View Full IU Detail

**As a** School user,
**I want to** enter I next to an IU record to view its full details,
**So that** I can see all header fields and associated SKU items.

**Acceptance Criteria:**
- Entering I on an IU row opens the full IU detail screen.
- The detail screen shows header information and a scrollable list of SKU items.
- After viewing, the user is returned to the search list.

---

## US-SGM674-005: Select and Return IU Number (Selection Mode)

**As a** calling program (such as SGM672),
**I want to** present this search screen and allow the user to select an IU with X,
**So that** the selected IU number is returned to the calling program.

**Acceptance Criteria:**
- In selection mode, the X option is available in the selection column.
- Selecting an IU with X returns the IU number to the calling program.
