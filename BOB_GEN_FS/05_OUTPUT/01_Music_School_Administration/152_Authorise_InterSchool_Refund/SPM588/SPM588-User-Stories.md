# SPM588 User Stories
## Authorise InterSchool Refund

**Program:** SPM588CL / SPM588  
**Module S No:** S152  

---

## Epic: Refund Authorisation

### US-001: Authorise an InterSchool Refund
**As a** school administrator,  
**I want to** authorise a pending inter-school refund transaction,  
**So that** the refund can be included in the next batch processing run.

**Acceptance Criteria:**
- Only refund records assigned to inter-school transactions are displayed
- The authorising user confirms via Enter/Cmd key
- Status is updated to 'A' (Authorised) on confirmation
- Authorising user ID and date are recorded

---

### US-002: Navigate Multiple Records
**As a** school administrator,  
**I want to** process multiple inter-school refund records in sequence,  
**So that** I can authorise several records without returning to the menu between each.

**Acceptance Criteria:**
- The FLAG/INCNTR loop in the CL keeps the session active after each authorisation
- The CMD parameter advances to the next pending record
- User can exit the loop at any time with F3 or F12

---

### US-003: View Current Record Status
**As a** school administrator,  
**I want to** see the current status of an inter-school refund before authorising,  
**So that** I do not accidentally re-authorise an already-processed record.

**Acceptance Criteria:**
- Already-authorised records display their current status
- No update action is permitted on authorised or processed records
- An explanatory message is shown if the record is ineligible

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Inter-school scope | US-001 |
| BR-002: Auth required before batch | US-001 |
| BR-003: School access restriction | US-001 |
| BR-004: CMD navigation | US-002 |
| BR-005: Status update to 'A' | US-001 |
| BR-006: Audit trail | US-001 |
| BR-007: No re-authorisation | US-003 |

---

## Source Download Status

None. All source files already staged locally.
