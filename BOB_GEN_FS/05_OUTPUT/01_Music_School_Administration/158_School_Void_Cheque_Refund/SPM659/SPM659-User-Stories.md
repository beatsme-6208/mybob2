# SPM659 User Stories
## School Void Cheque Refund

**Program:** SPM659CL / SPM659  
**Module S No:** S158  

---

## Epic: Cheque Refund Void Management

### US-001: Void an Issued Cheque Refund
**As a** school administrator,  
**I want to** void an issued cheque refund record,  
**So that** an invalid or lost cheque is marked as void and excluded from future processing.

**Acceptance Criteria:**
- Only cheque refund records in issued status can be voided
- User confirms the void action
- Status is updated to 'V' (Void)
- Voiding user ID and date are recorded

---

### US-002: Navigate Multiple Void Requests
**As a** school administrator,  
**I want to** process multiple cheque void requests in one session,  
**So that** I can handle a batch of invalid cheques efficiently.

**Acceptance Criteria:**
- FLAG/INCNTR loop keeps the session active after each void
- CMD parameter advances to the next cheque record
- User can exit at any time

---

### US-003: View Current Cheque Status
**As a** school administrator,  
**I want to** see the current status of a cheque refund before voiding,  
**So that** I do not accidentally void an already-voided record.

**Acceptance Criteria:**
- Already-voided records display 'V' status
- No void action permitted on already-voided records
- Explanatory message shown if ineligible

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Issued status only | US-001 |
| BR-002: SGM580 required | US-001 |
| BR-003: CMD navigation | US-002 |
| BR-004: Status to 'V' | US-001 |
| BR-005: Audit trail | US-001 |
| BR-006: No auto-replacement | US-001 |
| BR-007: No re-void | US-003 |

---

## Source Download Status

None. All source files already staged locally.
