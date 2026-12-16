# User Stories: Student IU Transaction Enquiry

**Module:** Student IU Transaction Enquiry
**Primary Program:** SST937 (CL: SST937CL)
**Menu Option S No:** 51

---

## US-SST937-001: View IU Transactions for a Student

**As a** School user,
**I want to** enter a student number and view all their IU transaction records,
**So that** I can review the history of items issued to that student via the IU process.

**Acceptance Criteria:**
- Entering a valid student number loads a scrollable list of IU transaction records.
- Each row shows the school store, transaction batch number, class number, course unit, teacher number, SKU number, SKU description, and status.
- The student's name is displayed next to the student number field.
- If the student number is blank, the error "Student Number must not be blank !" is shown.
- If the student does not exist, the error "Student not exist, please check !" is shown.

---

## US-SST937-002: Search for a Student

**As a** School user,
**I want to** press Cmd 03 to open the Student Search screen,
**So that** I can find the correct student without knowing their number.

**Acceptance Criteria:**
- Pressing Cmd 03 opens the Student Search screen (SST501).
- Selecting a student populates the student number and name, and loads their IU transactions.

---

## US-SST937-003: Page Through Transaction History

**As a** School user,
**I want to** use the Roll keys to page through a student's IU transaction history,
**So that** I can see all transactions when there are more than fit on a single screen page.

**Acceptance Criteria:**
- Roll Up loads the next page of transactions.
- Roll Down returns to the previous page.
- Up to 14 rows are displayed per page.

---

## US-SST937-004: Print IU Transaction Listing

**As a** School user,
**I want to** press Cmd 05 to print the student's IU transaction listing,
**So that** I have a hard-copy record of their IU history.

**Acceptance Criteria:**
- Pressing Cmd 05 prints the currently displayed student's IU transaction list.
- The print function is available when a valid student number is loaded.

---

## US-SST937-005: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** student IU transaction data is protected from unauthorised viewing.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
- The CL passes program name 'SST838' to SGM580 for shared access control purposes.
