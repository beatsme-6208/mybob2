# User Stories: Print Students IU Completion Listing

**Module:** Print Students IU Completion Listing
**Primary Program:** SST930 (CL: SST930CL)
**Menu Option S No:** 50

---

## US-SST930-001: Print IU Completion Listing for a Teacher

**As a** School user,
**I want to** enter a school store and teacher number and submit a batch print job for the IU Completion Listing,
**So that** a printed record of all completed student IU transactions for the teacher is produced.

**Acceptance Criteria:**
- The user enters a valid school store number and teacher number.
- Pressing Cmd 07 (Accept) submits the batch print job (SST931CL) to the standard job queue.
- A submission confirmation message is displayed.

---

## US-SST930-002: Print for a Specific Transaction Batch

**As a** School user,
**I want to** optionally enter a Transaction Batch number to restrict the listing to that batch,
**So that** I can produce a targeted report for a specific processing run.

**Acceptance Criteria:**
- If a Transaction Batch number is entered, only records for that batch are included in the report.
- If left blank, all completion records for the teacher are included.

---

## US-SST930-003: Search for a School Store

**As a** School user,
**I want to** press Cmd 02 to open a store search and select a store,
**So that** I can find the correct store without knowing its number.

**Acceptance Criteria:**
- Pressing Cmd 02 opens a store search screen.
- Selecting a store populates the store number and name on the main screen.

---

## US-SST930-004: Search for a Teacher

**As a** School user,
**I want to** press Cmd 03 to open a teacher search and select a teacher,
**So that** I can find the correct teacher without knowing their number.

**Acceptance Criteria:**
- Pressing Cmd 03 opens a teacher search screen.
- Selecting a teacher populates the teacher number and name on the main screen.

---

## US-SST930-005: Pre-Print Warning Acknowledgement

**As a** School user,
**I want to** be reminded to ensure all student IU transactions are processed before printing,
**So that** I do not produce an incomplete listing.

**Acceptance Criteria:**
- The warning text is displayed prominently on the screen before the user submits the job.

---

## US-SST930-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can print the IU Completion Listing,
**So that** report printing is restricted to authorised school staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
