# User Stories: Printing Of Students IU Check List

**Module:** Printing Of Students IU Check List
**Primary Program:** SST926 (CL: SST926CL)
**Menu Option S No:** 47

---

## US-SST926-001: Print an IU Check List for a Transaction

**As a** School user,
**I want to** enter or search for a Student IU Transaction number and print the IU Check List,
**So that** I have a printed record of which students are enrolled in the IU batch.

**Acceptance Criteria:**
- The user can enter a transaction number directly or search with Cmd 02.
- Batch details are displayed for review.
- Pressing Cmd 07 (Accept Print) submits the print job via SST927.

---

## US-SST926-002: Search for a Student IU Transaction

**As a** School user,
**I want to** press Cmd 02 to search for a Student IU Transaction number,
**So that** I can find the correct transaction without knowing the number.

**Acceptance Criteria:**
- Pressing Cmd 02 opens a search screen.
- Selecting a transaction populates the transaction number on the main screen.

---

## US-SST926-003: View Student List Before Printing

**As a** School user,
**I want to** press Cmd 03 to view the students in the batch before printing,
**So that** I can verify the student list is correct.

**Acceptance Criteria:**
- Pressing Cmd 03 displays the student list for the transaction.
- After viewing, the user is returned to the main screen.

---

## US-SST926-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can print IU check lists,
**So that** batch printing is restricted to authorised school staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
