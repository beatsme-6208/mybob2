# SPM229 User Stories
## Cash Refund List With Selected Reason

**Program:** SPM229CL / SPM229  
**Module S No:** S165  

---

## Epic: Cash Refund Reporting

### US-001: Generate a Cash Refund Report Filtered by Reason
**As a** school manager,  
**I want to** generate a list of cash refunds filtered by a specific refund reason code,  
**So that** I can analyse refunds by reason for audit or management review.

**Acceptance Criteria:**
- User selects refund reason code (MRSN) and school (MSCH)
- Report generated includes only cash refunds matching the specified reason and school
- Output is a printed report or spool file

---

### US-002: Filter by School
**As a** school manager,  
**I want to** restrict the cash refund list to a specific school,  
**So that** each school can review only its own refunds.

**Acceptance Criteria:**
- MSCH parameter restricts output to the specified school
- Report header identifies the school and reason code

---

### US-003: Exit Without Generating Report
**As a** school manager,  
**I want to** exit without generating the report,  
**So that** I can abandon the operation if needed.

**Acceptance Criteria:**
- F3 or F12 exits without producing output

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Reason-based filtering | US-001 |
| BR-002: School filtering | US-002 |
| BR-003: Work file member isolation | US-001 |
| BR-004: Batch report | US-001 |
| BR-005: SGM580 auth | US-001 |

---

## Source Download Status

None. All source files already staged locally.
