# User Stories: Exclusion Of Students From IU Batch

**Module:** Exclusion Of Students From IU Batch
**Primary Program:** SST929 (CL: SST929CL)
**Menu Option S No:** 48

---

## US-SST929-001: Exclude Students from an IU Batch

**As a** School user,
**I want to** enter or search for a Student IU Batch number and confirm the exclusion of students,
**So that** I can remove students from an IU batch before it is processed.

**Acceptance Criteria:**
- The user can enter a batch number directly or search with Cmd 02.
- Batch details are displayed for review.
- Pressing Cmd 07 (Accept) calls SST928 to perform the student exclusion.

---

## US-SST929-002: Search for a Student IU Batch

**As a** School user,
**I want to** press Cmd 02 to search for a Student IU Batch number,
**So that** I can find the correct batch without knowing the number.

**Acceptance Criteria:**
- Pressing Cmd 02 opens a search screen.
- Selecting a batch populates the batch number on the main screen.

---

## US-SST929-003: View Student List Before Excluding

**As a** School user,
**I want to** press Cmd 03 to view the students in the batch before confirming exclusion,
**So that** I can verify which students will be removed.

**Acceptance Criteria:**
- Pressing Cmd 03 displays the student list for the batch.
- After viewing, the user is returned to the main screen.

---

## US-SST929-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can perform student exclusions,
**So that** batch modifications are restricted to authorised staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
