# SPM074 User Stories
## Produce Auto-Cheque Register and Listing

**Program:** SPM074CL / SPM074 | **Module S No:** S178  

---

### US-001: Generate Auto-Cheque Register
**As a** finance administrator,  
**I want to** generate the auto-cheque register with assigned cheque numbers,  
**So that** each selected cheque refund record has a unique cheque number for printing.

**Acceptance Criteria:**
- Starting cheque number (QPWCHQ) and bank account (QAPBK#) entered
- Register assigns sequential cheque numbers from QPWCHQ
- Register report produced with cheque#, payee, amount, total

---

### US-002: Exit Without Generating
**As a** finance administrator, **I want to** exit without generating.

**Acceptance Criteria:** F3 or F12 exits without updates.

---

## Source Download Status

None. All source files already staged locally.
