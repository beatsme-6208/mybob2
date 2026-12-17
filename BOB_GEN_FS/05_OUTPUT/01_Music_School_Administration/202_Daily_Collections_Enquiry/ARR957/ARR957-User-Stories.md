# User Stories -- Daily Collections Enquiry

**Program:** ARR957  
**Menu Entry:** S No 202 -- Daily Collections Enquiry

---

## Epic: Daily Collections Review

### US-001 -- View Daily Collections

**As a** school cashier or administrator,  
**I want to** query all payment transactions collected on a specific date,  
**So that** I can verify and reconcile the day's collections.

**Acceptance Criteria:**
- I can enter a collection date on the selection screen
- The system retrieves all transactions for that date
- I can page through the results using Roll Up / Roll Down
- The display is read-only -- no changes can be made
- I can exit with F3 to return to the menu

---

### US-002 -- Filter Collections by School

**As a** regional administrator,  
**I want to** filter daily collections by school number,  
**So that** I can review transactions for a specific school only.

**Acceptance Criteria:**
- I can enter a school number as an optional filter
- Results are restricted to the specified school
- Blank school number shows all schools I have access to

---

## Notes

- No authentication at program level -- security via IBM i menu
- Read-only enquiry; no data modification allowed
- No CLP wrapper; ARR957 is called directly by the menu system
