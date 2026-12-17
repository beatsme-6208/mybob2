# SPM185 User Stories
## GIRO Refund Enquiry By Account Number

**Program:** SPM185  
**Module S No:** S156  

---

## Epic: GIRO Refund Visibility

### US-001: Search GIRO Refunds by Bank Account Number
**As a** school administrator,  
**I want to** search for GIRO refund records by bank account number,  
**So that** I can find all refunds associated with a specific bank account (which may span multiple students).

**Acceptance Criteria:**
- User enters bank account number; SPMRFQL2 (keyed by account#) is used to retrieve matching records
- Multiple students may share a bank account; all matching records are shown
- Key fields: student number, refund amount, submission date, status
- Screen header shows school name and date from MENUCTL

---

### US-002: Navigate Multiple Records
**As a** school administrator,  
**I want to** scroll through GIRO refund records for a bank account,  
**So that** I can review all associated refund entries.

**Acceptance Criteria:**
- Roll Up and Roll Down navigate the subfile
- End-of-file and start-of-file messages display at boundaries

---

### US-003: Exit the Enquiry
**As a** school administrator,  
**I want to** exit at any time,  
**So that** I can return to the menu.

**Acceptance Criteria:**
- F3 or F12 exits without changes (read-only enquiry)

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Account# as key | US-001 |
| BR-002: Enquiry only | US-001, US-002, US-003 |
| BR-003: No authentication | US-001 |
| BR-004: SPMRFQL2 keyed view | US-001 |
| BR-007: Multiple records per account | US-001, US-002 |

---

## Source Download Status

None. All source files already staged locally.
