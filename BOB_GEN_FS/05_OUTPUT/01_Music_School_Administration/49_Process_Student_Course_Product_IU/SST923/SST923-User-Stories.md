# User Stories: Process Student Course Product IU

**Module:** Process Student Course Product IU
**Primary Program:** SST923 (CL: SST923CL)
**Menu Option S No:** 49

---

## US-SST923-001: Process an IU Batch (Confirm Stock Cut)

**As a** School user with processing authority,
**I want to** enter a Student IU Batch number, review its details, and confirm processing,
**So that** the IU items are issued to enrolled students and the corresponding stock is deducted.

**Acceptance Criteria:**
- The user can enter or search for a batch number.
- Full batch details are displayed including IU info, course unit, store, expense code, and batch creator.
- A prominent irreversibility warning is shown before confirmation.
- Pressing Cmd 07 (Confirm IU Process) triggers stock deduction (DEL554CL) and prints the processed detail listing (SST917).
- Once confirmed, the batch status is updated to processed and the action cannot be reversed.

---

## US-SST923-002: Review Student Records Before Processing

**As a** School user,
**I want to** press Cmd 04 to view the student records in the batch before confirming,
**So that** I can ensure the correct students are included.

**Acceptance Criteria:**
- Pressing Cmd 04 displays the list of students enrolled in the batch.
- After viewing, the user is returned to the main screen.

---

## US-SST923-003: View Course IU SKU Items Before Processing

**As a** School user,
**I want to** press Cmd 05 to view the SKU items defined in the Course IU,
**So that** I can verify exactly what items will be issued to each student.

**Acceptance Criteria:**
- Pressing Cmd 05 displays the SKU items for the associated Course IU.
- After viewing, the user is returned to the main screen.

---

## US-SST923-004: Search for a Student IU Batch

**As a** School user,
**I want to** press Cmd 02 to search for a Student IU Batch number,
**So that** I can find the correct batch without knowing the number.

**Acceptance Criteria:**
- Pressing Cmd 02 opens a batch search screen.
- Selecting a batch populates the batch number field.

---

## US-SST923-005: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can confirm IU processing,
**So that** irreversible stock cuts are restricted to authorised personnel.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
