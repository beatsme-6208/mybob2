# User Stories: Course Product IU Inactive/Void

**Module:** Course Product IU Inactive/Void
**Primary Program:** SGM677 (CL: SGM677CL)
**Menu Option S No:** 42

---

## US-SGM677-001: Void an Existing Course IU

**As a** School user,
**I want to** enter a Course IU Number and confirm it as Inactive or Void,
**So that** the IU is deactivated and no further processing occurs against it.

**Acceptance Criteria:**
- The user can enter or look up a Course IU Number.
- The IU header and SKU items are displayed for review before confirmation.
- Pressing Cmd 08 marks the IU as Inactive/Void.
- The updated status is reflected immediately in the IU header record.

---

## US-SGM677-002: Review SKU Items Before Voiding

**As a** School user,
**I want to** review all SKU items associated with an IU before confirming Inactive/Void,
**So that** I can verify the contents are correct and avoid accidental voiding of the wrong IU.

**Acceptance Criteria:**
- The detail view shows all SKU items in a scrollable subfile.
- SKU number, model number, unit of measure, description, and quantity are visible.
- The user can scroll through the list using the Roll keys.

---

## US-SGM677-003: Navigate to IU Search from Entry Screen

**As a** School user,
**I want to** press Cmd 03 to open the Course IU Search screen from the entry screen,
**So that** I can find the correct IU number without having to know it by memory.

**Acceptance Criteria:**
- Pressing Cmd 03 opens the Course IU Search screen.
- Selecting an IU populates the IU Number field on the entry screen.

---

## US-SGM677-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure that only authorised SCH users at minimum level 1 can access this screen,
**So that** IU voiding is restricted to authorised personnel.

**Acceptance Criteria:**
- Unauthorised users (not SCH or below level 1) are denied access and the session ends.
- Authorised users proceed to the entry screen without further interruption.
