# SPM209 User Stories
## GIRO Refund Submitted Batch Enquiry

**Program:** SPM209  
**Module S No:** S154  

---

## Epic: GIRO Refund Batch Visibility

### US-001: View Submitted GIRO Refund Batches
**As a** school administrator,  
**I want to** view a list of GIRO refund batches that have been submitted,  
**So that** I can monitor the status of submitted refund batches and confirm they have been processed.

**Acceptance Criteria:**
- The subfile displays all submitted GIRO refund batches
- Batches are shown in reverse chronological order (latest first) since the 18/04/2022 amendment
- Key information is visible: batch number, submission date, status, record count, total amount
- The screen header shows the school name and date from MENUCTL

---

### US-002: Position to a Specific Batch
**As a** school administrator,  
**I want to** jump to a specific batch number or date in the subfile,  
**So that** I can quickly locate a particular batch without scrolling through the full list.

**Acceptance Criteria:**
- The SFLLOC field allows the user to enter a batch number or date to position the subfile
- The subfile repositions to the nearest matching entry
- An error message is displayed if the entered value is invalid
- If no match found, the subfile positions to the nearest entry

---

### US-003: Scroll the Batch List
**As a** school administrator,  
**I want to** scroll up and down through submitted batches,  
**So that** I can review older submissions.

**Acceptance Criteria:**
- Roll Up and Roll Down keys navigate the subfile
- End-of-file and start-of-file messages display when boundaries are reached
- Scrolling is smooth and does not lose the current position

---

### US-004: Exit the Enquiry
**As a** school administrator,  
**I want to** exit the batch enquiry at any time,  
**So that** I can return to the menu.

**Acceptance Criteria:**
- F3 or F12 exits without any changes (enquiry only -- no changes possible)
- Return is immediate

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Enquiry only | US-001 |
| BR-002: Submitted batches only | US-001 |
| BR-003: Latest first | US-001 |
| BR-004: SFLLOC navigation | US-002 |
| BR-005: 15 error messages | US-002, US-003 |
| BR-006: Screen header from MENUCTL | US-001 |
| BR-008: SPMGRH source file | US-001 |

---

## Source Download Status

None. All source files already staged locally.
