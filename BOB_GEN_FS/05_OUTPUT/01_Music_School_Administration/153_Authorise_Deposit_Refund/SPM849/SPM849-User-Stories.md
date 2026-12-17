# SPM849 User Stories
## Authorise Deposit Refund

**Program:** SPM849CL / SPM849  
**Module S No:** S153  

---

## Epic: Deposit Refund Authorisation

### US-001: Authorise a Deposit Refund
**As a** school administrator,  
**I want to** authorise a pending deposit refund request,  
**So that** the student's deposit can be refunded through the payment process.

**Acceptance Criteria:**
- The interactive screen displays the deposit refund record details
- The user confirms the authorisation
- Status is updated to 'A' (Authorised)
- Work file is used to stage the data for the interactive session

---

### US-002: Session Isolation
**As a** school administrator,  
**I want to** run deposit refund authorisation concurrently with other users,  
**So that** multiple school administrators can authorise different deposit refunds at the same time.

**Acceptance Criteria:**
- Each user session receives a unique member name from MBRGET
- Data for one session does not interfere with another user's session
- Work file members are cleaned up at session end

---

### US-003: Exit Without Authorising
**As a** school administrator,  
**I want to** exit the deposit refund authorisation screen without making changes,  
**So that** I can abandon the operation if needed.

**Acceptance Criteria:**
- F3 or F12 exits without updating any refund record
- Work file members are cleaned up regardless of how the session ends

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Work file member isolation | US-002 |
| BR-002: Deposit refund scope | US-001 |
| BR-003: No SGM580 auth | US-001 |
| BR-004: Work file cleanup | US-002, US-003 |
| BR-005: Status to 'A' on authorisation | US-001 |
| BR-006: Logical view linkage | US-001 |
| BR-007: Concurrent user protection | US-002 |

---

## Source Download Status

None. All source files already staged locally.
