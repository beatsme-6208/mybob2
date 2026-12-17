# SPM935 User Stories
## Cancel CHQ/GIRO Refund Request

**Program:** SPM935CL / SPM935  
**Domain:** Refund and Payment Management  
**Module S No:** S151  

---

## Epic: Refund Lifecycle Management

### US-001: Cancel a Requested Refund
**As a** school administrator,  
**I want to** cancel a CHQ or GIRO refund request that is in Requested status,  
**So that** the refund is not processed in the next batch run.

**Acceptance Criteria:**
- The system displays only refund records with status 'R' (Requested) for the given batch number
- The user can select one or more records to cancel
- Selected records are updated to status 'C' (Cancelled)
- The cancelling user's ID, date, and cancel code are recorded against each cancelled record
- Cancelled records no longer appear in subsequent batch processing runs
- A confirmation message is displayed after successful cancellation

---

### US-002: View Refund Records Pending Cancellation
**As a** school administrator,  
**I want to** view all refund requests in Requested status before deciding which to cancel,  
**So that** I can make an informed decision about which records to cancel.

**Acceptance Criteria:**
- The subfile displays key details: refund type (CHQ/GIRO), student number, amount, batch number
- Records are displayed only for the batch number passed as parameter
- Scroll/roll navigation is available when the list exceeds one screen
- The screen header shows the school name and current date from MENUCTL

---

### US-003: Exit Without Cancellation
**As a** school administrator,  
**I want to** exit the cancellation screen without making any changes,  
**So that** I can abandon the operation if I selected the wrong batch or changed my mind.

**Acceptance Criteria:**
- Pressing F3 or F12 exits without updating any records
- No cancellation records are written if the user exits without selecting
- The system returns cleanly to the calling menu

---

## Business Rules Referenced

| Rule | Story |
|---|---|
| BR-001: Status 'R' records only | US-001, US-002 |
| BR-002: REFTXN='Q' routing | US-001 |
| BR-003: Batch number linkage | US-001, US-002 |
| BR-004: Authorised users only | US-001 |
| BR-005: Cancellation irreversible | US-001 |
| BR-006: Secondary cancel code stored | US-001 |
| BR-008: Audit trail written | US-001 |

---

## Source Download Status

None. All source files already staged locally.
