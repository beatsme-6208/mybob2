# SPM199 User Stories
## GIRO Refund Enquiry By Customer Reference Number

**Program:** SPM199  
**Module S No:** S157  

---

## Epic: GIRO Refund Visibility

### US-001: Search GIRO Refunds by Customer Reference
**As a** school administrator,  
**I want to** search for GIRO refund records by customer reference number,  
**So that** I can locate a specific refund transaction using the reference supplied by the student or bank.

**Acceptance Criteria:**
- User enters customer reference number; matching records are displayed
- All refund records with that customer reference are shown
- Key fields: student number, refund amount, date, status

---

### US-002: Navigate Results
**As a** school administrator,  
**I want to** scroll through results for a customer reference,  
**So that** I can review all associated refund entries.

**Acceptance Criteria:**
- Roll Up and Roll Down navigate the subfile
- Boundary messages display at end/start of file

---

### US-003: Exit
**As a** school administrator,  
**I want to** exit at any time,  
**So that** I can return to the menu.

**Acceptance Criteria:**
- F3 or F12 exits without changes

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Customer reference as key | US-001 |
| BR-002: Enquiry only | US-001 |
| BR-003: No authentication | US-001 |
| BR-004: Multiple records possible | US-001, US-002 |

---

## Source Download Status

None. All source files already staged locally.
