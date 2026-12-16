# User Stories: Student Course Product IU Generation

**Module:** Student Course Product IU Generation
**Primary Program:** SST920 (CL: SST920CL)
**Menu Option S No:** 46

---

## US-SST920-001: View Student IU Batches for a Store

**As a** School user,
**I want to** enter a school store number and view the associated student IU batches,
**So that** I can see all IU batches pending or in progress for that school.

**Acceptance Criteria:**
- Entering a store number and pressing Cmd 02 (Search) refreshes the list to show only batches for that store.
- Each batch row shows the batch number, course unit, expense code, IU number, creation date, student count, and status.

---

## US-SST920-002: Select a Batch for Processing

**As a** School user,
**I want to** enter X next to a batch row and press Cmd 07 to select it,
**So that** I can proceed to the next stage of IU processing for that batch.

**Acceptance Criteria:**
- Selecting a batch with X and pressing Cmd 07 passes the batch number to SST921CL.
- The batch detail or processing screen opens with the selected batch loaded.

---

## US-SST920-003: Create a New Student IU Batch

**As a** School user,
**I want to** press Cmd 09 to add a new student IU batch,
**So that** I can initiate the IU generation process for a new group of students.

**Acceptance Criteria:**
- Pressing Cmd 09 opens the new batch creation screen (SST921CL).
- After creating the batch, the user is returned to the list which shows the new batch.

---

## US-SST920-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** IU batch management is restricted to authorised school staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
