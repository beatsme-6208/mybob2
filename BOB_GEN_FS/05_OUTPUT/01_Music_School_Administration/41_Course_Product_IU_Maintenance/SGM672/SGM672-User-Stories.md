# User Stories: Course Product IU Maintenance

**Module:** Course Product IU Maintenance
**Primary Program:** SGM672 (CL: SGM672CL)
**Menu Option S No:** 41

---

## US-SGM672-001: Create a New Course IU Record

**As an** Education user,
**I want to** generate a new Course IU number and enter the associated IU details,
**So that** physical items (SKUs) required for a course unit can be formally defined for a specific date range.

**Acceptance Criteria:**
- The system generates a unique IU number when the user requests a new entry.
- The user can enter IU description, course unit code, expense code, expense store, start date, end date, SKU option, and special instructions.
- Pressing Cmd 07 (Accept) saves the new IU record.
- If any required field is missing or invalid, an inline error is displayed and the record is not saved.

---

## US-SGM672-002: Retrieve and Update an Existing IU Record

**As an** Education user,
**I want to** enter an existing Course IU Number and retrieve its details for review or update,
**So that** I can correct or amend an IU without recreating it from scratch.

**Acceptance Criteria:**
- Entering an existing IU number and pressing Enter loads the IU header details.
- If the IU number does not exist, an error message is displayed.
- Modified fields are saved when the user presses Cmd 07 (Accept).

---

## US-SGM672-003: Navigate to Course IU Search

**As an** Education user,
**I want to** press Cmd 03 to open the Course IU Search screen,
**So that** I can look up and return an IU number without having to know it in advance.

**Acceptance Criteria:**
- Pressing Cmd 03 opens the Course IU Search screen (SGM674).
- Selecting an IU from the search screen populates the Course IU Number field.

---

## US-SGM672-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure that only authorised Education users at minimum access level C can access this screen,
**So that** IU records are protected from unauthorised creation or modification.

**Acceptance Criteria:**
- If a user does not belong to the EDU group or is below level C, the session ends without displaying the screen.
- Authorised users proceed to the maintenance screen without further interruption.
