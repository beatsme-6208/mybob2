# SPM626 User Stories
## School Manual Cheque Refund Entry

**Program:** SPM626CL / SPM626 | **Module S No:** S181  

---

### US-001: Enter a Manual Cheque Refund
**As a** school administrator,  
**I want to** enter a manual cheque refund request,  
**So that** a student can be refunded by a manually-issued cheque outside the auto-cheque process.

**Acceptance Criteria:**
- User enters cheque details: amount, payee, reason, cheque number
- Amount validated against student credit balance
- New SPMCHQ record created with audit trail

---

### US-002: Update or View an Existing Manual Cheque Refund
**As a** school administrator,  
**I want to** update or view an existing manual cheque refund record,  
**So that** I can correct entry errors or review the record.

**Acceptance Criteria:**
- CMD parameter enables Inquiry and Update modes
- Update writes audit trail (user ID, date)

---

## Source Download Status

None. All source files already staged locally.
